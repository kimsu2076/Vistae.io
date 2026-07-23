package egovframework.vistae.work.service.impl;

import java.util.List;

import org.egovframe.rte.psl.dataaccess.mapper.Mapper;

import egovframework.vistae.work.service.WorkVO;

@Mapper("workMapper")
public interface WorkMapper {

	List<WorkVO> selectWorkList(WorkVO searchVO) throws Exception;

	int selectWorkListTotCnt(WorkVO searchVO) throws Exception;

	WorkVO selectWorkByUciCode(WorkVO vo) throws Exception;

	void insertWork(WorkVO vo) throws Exception;

	void updateWork(WorkVO vo) throws Exception;

	void deleteWork(WorkVO vo) throws Exception;

	void updateEmbedding(WorkVO vo) throws Exception;

	/** 장르 카테고리(중복 제거, TRIM) 목록 */
	List<String> selectGenreList() throws Exception;
}
