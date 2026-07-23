"""
문장 분할 등 텍스트 유틸
Vistae.io_Python_FastAPI_KR-SBERT_Guide.md §8
"""

from __future__ import annotations

import re
from typing import List


def split_sentences(text: str) -> List[str]:
    """작품 본문을 문장 단위로 분할."""
    if not text:
        return []
    parts = re.split(r"(?<=[.!?。？！])\s+|\n+", text.strip())
    return [p.strip() for p in parts if p and p.strip()]
