"""
KR-SBERT 모델 로딩 및 embedding 생성
Vistae.io_Python_FastAPI_KR-SBERT_Guide.md §5.1
"""

from __future__ import annotations

from typing import List, Optional

import numpy as np

from config import FALLBACK_MODEL_NAME, MODEL_NAME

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


def get_embedding(text: str) -> list:
    """단일 텍스트를 embedding 벡터로 변환"""
    vectors = get_embeddings([text or ""])
    return vectors[0] if vectors else []


def get_embeddings(texts: list) -> list:
    """여러 텍스트를 한 번에 embedding"""
    arr = get_embeddings_numpy(texts)
    return arr.tolist()


def get_embeddings_numpy(texts: List[str]) -> np.ndarray:
    """NumPy 배열로 embedding 반환 (유사도 계산용)."""
    if not texts:
        return np.zeros((0, 1), dtype=float)

    cleaned = [t if t is not None else "" for t in texts]

    load_model()
    if _model is not None:
        emb = _model.encode(cleaned, convert_to_numpy=True, normalize_embeddings=True)
        return np.asarray(emb, dtype=float)

    return _tfidf_embeddings(cleaned)


def _tfidf_embeddings(texts: List[str]) -> np.ndarray:
    from sklearn.feature_extraction.text import TfidfVectorizer

    # 빈 문자열만 있으면 0 벡터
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
