"""
Cosine similarity 및 Top-K 매칭
Vistae.io_Python_FastAPI_KR-SBERT_Guide.md §5.2
"""

from __future__ import annotations

from typing import List, Sequence, Tuple

import numpy as np
from numpy.linalg import norm


def cosine_similarity(vec1: list, vec2: list) -> float:
    """두 벡터의 cosine similarity (0~1)."""
    a = np.asarray(vec1, dtype=float)
    b = np.asarray(vec2, dtype=float)
    denom = float(norm(a) * norm(b))
    if denom == 0.0:
        return 0.0
    return float(np.dot(a, b) / denom)


def cosine_similarity_matrix(query: np.ndarray, candidates: np.ndarray) -> np.ndarray:
    """query (d,) vs candidates (n, d) → (n,) scores."""
    if candidates.size == 0:
        return np.zeros((0,), dtype=float)
    q = np.asarray(query, dtype=float)
    c = np.asarray(candidates, dtype=float)
    qn = norm(q)
    cn = norm(c, axis=1)
    denom = qn * cn
    denom[denom == 0] = 1.0
    return (c @ q) / denom


def find_top_similar(
    query_embedding: list,
    candidate_embeddings: list,
    top_k: int = 5,
) -> List[Tuple[int, float]]:
    """
    query_embedding과 후보 embedding 리스트를 비교하여
    상위 top_k개 인덱스와 점수를 반환
    """
    if not candidate_embeddings:
        return []

    scores: List[Tuple[int, float]] = []
    for idx, cand in enumerate(candidate_embeddings):
        score = cosine_similarity(query_embedding, cand)
        scores.append((idx, score))

    scores.sort(key=lambda x: x[1], reverse=True)
    return scores[: max(0, top_k)]


def find_top_similar_numpy(
    query: np.ndarray,
    candidates: np.ndarray,
    top_k: int = 5,
) -> List[Tuple[int, float]]:
    sims = cosine_similarity_matrix(query, candidates)
    if sims.size == 0:
        return []
    k = min(max(0, top_k), len(sims))
    order = np.argsort(-sims)[:k]
    return [(int(i), float(sims[i])) for i in order]
