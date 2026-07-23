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

# 문서 전체 임베딩: 청킹 후 평균 풀링 (BERT 512 토큰 한계 완화)
# 한글 기준 대략 1토큰 ≈ 2~3자 → 256토큰 근처를 글자 수로 근사
CHUNK_SIZE_CHARS = 512
CHUNK_OVERLAP_CHARS = 64
# 문서당 최대 청크 수 (과도한 추론 시간 방지)
MAX_CHUNKS_PER_DOC = 40

# 문장 단위 분석 제한 (대량 비교 시 성능 보호)
MAX_SOURCE_SENTENCES = 20
MAX_TARGET_SENTENCES_PER_WORK = 50
SENTENCE_SIMILARITY_THRESHOLD = 0.3
MAX_SENTENCE_MATCHES = 30
