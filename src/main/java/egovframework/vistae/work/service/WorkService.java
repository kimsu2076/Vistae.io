package egovframework.vistae.work.service;

import java.util.List;

public interface WorkService {

	List<WorkVO> selectWorkList(WorkVO searchVO) throws Exception;

	int selectWorkListTotCnt(WorkVO searchVO) throws Exception;

	WorkVO selectWorkByUciCode(WorkVO vo) throws Exception;

	void insertWork(WorkVO vo) throws Exception;

	void updateWork(WorkVO vo) throws Exception;

	void deleteWork(WorkVO vo) throws Exception;

	void updateEmbedding(WorkVO vo) throws Exception;

	/** 장르 카테고리 목록 (검색 드롭다운용) */
	List<String> selectGenreList() throws Exception;
}
