"""
KR-SBERT 모델 로딩 및 embedding 생성
Vistae.io_Python_FastAPI_KR-SBERT_Guide.md §5.1

문서 단위 비교 시: 청킹 후 평균 풀링 (512 토큰 한계 완화)
문장 단위 비교 시: 단일 청크 encode (청킹 없음)
"""

from __future__ import annotations

from typing import List, Optional

import numpy as np
from numpy.linalg import norm

from config import (
    CHUNK_OVERLAP_CHARS,
    CHUNK_SIZE_CHARS,
    FALLBACK_MODEL_NAME,
    MAX_CHUNKS_PER_DOC,
    MODEL_NAME,
)

_model = None
_model_name_loaded: Optional[str] = None
_model_load_failed = False
_use_tfidf_fallback = False


def is_model_loaded() -> bool:
    return _model is not None or _use_tfidf_fallback


def get_loaded_model_name() -> str:
    if _use_tfidf_fallback:
        return "tfidf-fallback"
    return _model_name_loaded or "not-loaded"


def load_model(model_name: Optional[str] = None):
    """서버 시작 시 한 번만 로딩 (전역). 실패 시 TF-IDF 폴백."""
    global _model, _model_name_loaded, _model_load_failed, _use_tfidf_fallback

    if _model is not None or _use_tfidf_fallback:
        return _model

    if _model_load_failed and _use_tfidf_fallback:
        return None

    candidates = []
    if model_name:
        candidates.append(model_name)
    candidates.extend([MODEL_NAME, FALLBACK_MODEL_NAME])

    seen = set()
    for name in candidates:
        if name in seen:
            continue
        seen.add(name)
        try:
            from sentence_transformers import SentenceTransformer

            print(f"[embedding] Loading model: {name} ...")
            _model = SentenceTransformer(name)
            _model_name_loaded = name
            _use_tfidf_fallback = False
            print(f"[embedding] Model loaded: {name}")
            return _model
        except Exception as ex:
            print(f"[embedding] Failed to load {name}: {ex}")

    _model_load_failed = True
    _use_tfidf_fallback = True
    _model_name_loaded = "tfidf-fallback"
    print("[embedding] Using TF-IDF fallback (sentence-transformers unavailable)")
    return None


def chunk_text(
    text: str,
    chunk_size: int = CHUNK_SIZE_CHARS,
    overlap: int = CHUNK_OVERLAP_CHARS,
    max_chunks: int = MAX_CHUNKS_PER_DOC,
) -> List[str]:
    """
    긴 문서를 글자 단위 슬라이딩 윈도우로 분할.
    (토크나이저 없이 동작; 한글 문서 근사)
    """
    if text is None:
        return [""]
    cleaned = text.strip()
    if not cleaned:
        return [""]
    if chunk_size <= 0 or len(cleaned) <= chunk_size:
        return [cleaned]

    overlap = max(0, min(overlap, chunk_size - 1))
    step = chunk_size - overlap
    chunks: List[str] = []
    start = 0
    while start < len(cleaned) and len(chunks) < max_chunks:
        end = start + chunk_size
        chunks.append(cleaned[start:end])
        if end >= len(cleaned):
            break
        start += step
    return chunks


def _l2_normalize(vec: np.ndarray) -> np.ndarray:
    n = float(norm(vec))
    if n == 0.0:
        return vec
    return vec / n


def _encode_raw(texts: List[str]) -> np.ndarray:
    """청킹 없이 텍스트 목록을 바로 encode."""
    if not texts:
        return np.zeros((0, 1), dtype=float)

    cleaned = [t if t is not None else "" for t in texts]
    load_model()
    if _model is not None:
        emb = _model.encode(cleaned, convert_to_numpy=True, normalize_embeddings=True)
        return np.asarray(emb, dtype=float)
    return _tfidf_embeddings(cleaned)


def get_embedding(text: str) -> list:
    """단일 (짧은) 텍스트 → embedding 벡터. 문장 단위용."""
    vectors = get_embeddings([text or ""])
    return vectors[0] if vectors else []


def get_embeddings(texts: list) -> list:
    """여러 짧은 텍스트 일괄 embedding (청킹 없음)."""
    arr = get_embeddings_numpy(texts)
    return arr.tolist()


def get_embeddings_numpy(texts: List[str]) -> np.ndarray:
    """
    짧은 텍스트(문장 등)용. 청킹하지 않고 encode.
    """
    return _encode_raw(texts)


def get_document_embedding(text: str) -> np.ndarray:
    """
    문서 1건: 청크 encode → 평균 풀링 → L2 정규화.
    """
    chunks = chunk_text(text or "")
    emb = _encode_raw(chunks)
    if emb.size == 0:
        return np.zeros((1,), dtype=float)
    mean_vec = emb.mean(axis=0)
    return _l2_normalize(mean_vec)


def get_document_embeddings_numpy(texts: List[str]) -> np.ndarray:
    """
    여러 문서 각각 청킹+평균 풀링.
    청크를 모아 한 번에 encode 한 뒤 문서별로 평균 (속도 고려).
    """
    if not texts:
        return np.zeros((0, 1), dtype=float)

    all_chunks: List[str] = []
    owners: List[int] = []
    for i, t in enumerate(texts):
        chunks = chunk_text(t or "")
        for c in chunks:
            all_chunks.append(c)
            owners.append(i)

    chunk_embs = _encode_raw(all_chunks)
    if chunk_embs.ndim == 1:
        chunk_embs = chunk_embs.reshape(1, -1)

    dim = chunk_embs.shape[1]
    n_docs = len(texts)
    sums = np.zeros((n_docs, dim), dtype=float)
    counts = np.zeros((n_docs,), dtype=float)

    for row, doc_i in enumerate(owners):
        sums[doc_i] += chunk_embs[row]
        counts[doc_i] += 1.0

    counts[counts == 0] = 1.0
    means = sums / counts[:, None]
    # 문서별 L2 정규화
    norms = np.linalg.norm(means, axis=1, keepdims=True)
    norms[norms == 0] = 1.0
    return means / norms


def _tfidf_embeddings(texts: List[str]) -> np.ndarray:
    from sklearn.feature_extraction.text import TfidfVectorizer

    if all(not (t or "").strip() for t in texts):
        return np.zeros((len(texts), 1), dtype=float)

    vectorizer = TfidfVectorizer()
    try:
        matrix = vectorizer.fit_transform(texts)
    except ValueError:
        return np.zeros((len(texts), 1), dtype=float)

    vectors = matrix.toarray().astype(float)
    norms = np.linalg.norm(vectors, axis=1, keepdims=True)
    norms[norms == 0] = 1.0
    return vectors / norms
