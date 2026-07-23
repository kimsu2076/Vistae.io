"""
Vistae.io Analysis Server — FastAPI 진입점
KR-SBERT 유사도 분석 (eGovFrame 연동)
"""

from __future__ import annotations

from typing import List

import uvicorn
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from config import (
    CHUNK_OVERLAP_CHARS,
    CHUNK_SIZE_CHARS,
    DEFAULT_TOP_K,
    HOST,
    MAX_SENTENCE_MATCHES,
    MAX_SOURCE_SENTENCES,
    MAX_TARGET_SENTENCES_PER_WORK,
    MODEL_NAME,
    PORT,
    SENTENCE_SIMILARITY_THRESHOLD,
)
from models.schemas import (
    AnalyzeRequest,
    AnalyzeResponse,
    OverallMatch,
    SentenceMatch,
    SimilarWork,
)
from services.embedding import (
    get_document_embeddings_numpy,
    get_embeddings_numpy,
    get_loaded_model_name,
    is_model_loaded,
    load_model,
)
from services.similarity import find_top_similar_numpy
from utils.text_utils import split_sentences

app = FastAPI(
    title="Vistae.io Analysis Server",
    description="KR-SBERT 기반 유사도 분석 (eGovFrame 연동)",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.on_event("startup")
def startup_event():
    """서버 시작 시 모델 미리 로딩"""
    load_model()


@app.get("/")
@app.get("/health")
def health_check():
    return {
        "status": "ok",
        "message": "Vistae.io Analysis Server is running",
        "model_config": MODEL_NAME,
        "model": get_loaded_model_name(),
        "model_loaded": is_model_loaded(),
        "document_embedding": "chunk_mean_pool",
        "chunk_size_chars": CHUNK_SIZE_CHARS,
        "chunk_overlap_chars": CHUNK_OVERLAP_CHARS,
    }


@app.post("/analyze", response_model=AnalyzeResponse)
def analyze(request: AnalyzeRequest):
    """
    제출 텍스트 vs eGovFrame 이 전달한 기존 작품 목록 유사도 분석.
    - overall_matches: 문서 단위 (청킹 + 평균 풀링 임베딩) Top-K
    - sentence_matches: 문장 단위 세부 매칭 (청킹 없음)
    """
    submitted_text = request.text or ""
    works = [w for w in (request.works or []) if (w.text or "").strip()]
    top_k = request.top_k if request.top_k and request.top_k > 0 else DEFAULT_TOP_K

    overall_matches: List[OverallMatch] = []
    guide_results: List[SimilarWork] = []

    if works:
        # 문서 전체: 청크 encode → 평균 풀링 → 코사인
        corpus = [submitted_text] + [w.text for w in works]
        embeddings = get_document_embeddings_numpy(corpus)
        query_emb = embeddings[0]
        cand_emb = embeddings[1:]

        ranked = find_top_similar_numpy(query_emb, cand_emb, top_k=min(top_k, len(works)))
        for idx, score in ranked:
            work = works[idx]
            overall_matches.append(
                OverallMatch(
                    uci_code=work.uci_code or "",
                    title=work.title or "",
                    author=work.author or "",
                    similarity=round(float(score), 4),
                )
            )
            guide_results.append(
                SimilarWork(
                    uci_code=work.uci_code or "",
                    title=work.title or "",
                    author=work.author or "",
                    similarity_score=round(float(score), 4),
                )
            )

    sentence_matches: List[SentenceMatch] = []
    source_sentences = split_sentences(submitted_text)[:MAX_SOURCE_SENTENCES]

    if source_sentences and works:
        from services.similarity import cosine_similarity

        work_sentences = [
            split_sentences(w.text)[:MAX_TARGET_SENTENCES_PER_WORK] for w in works
        ]

        for source in source_sentences:
            best_sim = 0.0
            best_work = None
            best_target = ""

            for w_idx, w in enumerate(works):
                targets = work_sentences[w_idx]
                if not targets:
                    continue
                pair_emb = get_embeddings_numpy([source] + targets)
                src_vec = pair_emb[0].tolist()
                for t_idx, target in enumerate(targets):
                    sim = cosine_similarity(src_vec, pair_emb[t_idx + 1].tolist())
                    if sim > best_sim:
                        best_sim = sim
                        best_work = w
                        best_target = target

            if best_work is not None and best_sim >= SENTENCE_SIMILARITY_THRESHOLD:
                sentence_matches.append(
                    SentenceMatch(
                        source_sentence=source,
                        target_uci_code=best_work.uci_code or "",
                        target_title=best_work.title or "",
                        target_sentence=best_target,
                        similarity=round(best_sim, 4),
                    )
                )

        sentence_matches.sort(key=lambda m: m.similarity, reverse=True)
        sentence_matches = sentence_matches[:MAX_SENTENCE_MATCHES]

    return AnalyzeResponse(
        overall_matches=overall_matches,
        sentence_matches=sentence_matches,
        query_length=len(submitted_text),
        results=guide_results,
    )


if __name__ == "__main__":
    uvicorn.run("main:app", host=HOST, port=PORT, reload=True)
