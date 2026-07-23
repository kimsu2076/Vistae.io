"""
Vistae.io 분석 서버 설정
"""

# KR-SBERT 추천 모델 (가이드)
# - snunlp/KR-SBERT-V40K-klueNLI-augSTS  (정확도 우선)
# - jhgan/ko-sroberta-multitask          (대안)
MODEL_NAME = "snunlp/KR-SBERT-V40K-klueNLI-augSTS"
FALLBACK_MODEL_NAME = "jhgan/ko-sroberta-multitask"

# Uvicorn
HOST = "0.0.0.0"
PORT = 8000

# 유사도 기본값
DEFAULT_TOP_K = 10

# 문장 단위 분석 제한 (대량 비교 시 성능 보호)
MAX_SOURCE_SENTENCES = 20
MAX_TARGET_SENTENCES_PER_WORK = 50
SENTENCE_SIMILARITY_THRESHOLD = 0.3
MAX_SENTENCE_MATCHES = 30
