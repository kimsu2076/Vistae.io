"""
요청/응답 Pydantic 스키마
- 가이드 §5.3 기본 형태
- eGovFrame AnalysisServiceImpl 연동 형태
"""

from __future__ import annotations

from typing import List, Optional

from pydantic import BaseModel, Field


# --- 가이드 기본 형태 ---

class SimilarWork(BaseModel):
    uci_code: str
    title: str
    author: str
    similarity_score: float


class AnalyzeRequestSimple(BaseModel):
    text: str
    top_k: int = 5


class AnalyzeResponseSimple(BaseModel):
    query_length: int
    results: List[SimilarWork]


# --- eGovFrame 연동 (AnalysisServiceImpl) ---

class WorkItem(BaseModel):
    uci_code: str = ""
    title: str = ""
    author: str = ""
    text: str = ""


class AnalyzeRequest(BaseModel):
    """Java 가 보내는 본문 + 비교 대상 작품 목록."""
    title: Optional[str] = ""
    author: Optional[str] = ""
    text: str
    works: List[WorkItem] = Field(default_factory=list)
    top_k: int = 10


class OverallMatch(BaseModel):
    uci_code: str
    title: str
    author: str
    similarity: float


class SentenceMatch(BaseModel):
    source_sentence: str
    target_uci_code: str
    target_title: str
    target_sentence: str
    similarity: float


class AnalyzeResponse(BaseModel):
    overall_matches: List[OverallMatch] = Field(default_factory=list)
    sentence_matches: List[SentenceMatch] = Field(default_factory=list)
    # 가이드 호환 필드 (선택)
    query_length: Optional[int] = None
    results: Optional[List[SimilarWork]] = None
