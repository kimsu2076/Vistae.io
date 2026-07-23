package egovframework.vistae.work.service.impl;

import java.util.List;

import javax.annotation.Resource;

import org.egovframe.rte.fdl.cmmn.EgovAbstractServiceImpl;
import org.springframework.stereotype.Service;

import egovframework.vistae.work.service.WorkService;
import egovframework.vistae.work.service.WorkVO;

@Service("workService")
public class WorkServiceImpl extends EgovAbstractServiceImpl implements WorkService {

	@Resource(name = "workMapper")
	private WorkMapper workMapper;

	@Override
	public List<WorkVO> selectWorkList(WorkVO searchVO) throws Exception {
		return workMapper.selectWorkList(searchVO);
	}

	@Override
	public int selectWorkListTotCnt(WorkVO searchVO) throws Exception {
		return workMapper.selectWorkListTotCnt(searchVO);
	}

	@Override
	public WorkVO selectWorkByUciCode(WorkVO vo) throws Exception {
		WorkVO result = workMapper.selectWorkByUciCode(vo);
		if (result == null) {
			throw processException("info.nodata.msg");
		}
		return result;
	}

	@Override
	public void insertWork(WorkVO vo) throws Exception {
		workMapper.insertWork(vo);
	}

	@Override
	public void updateWork(WorkVO vo) throws Exception {
		workMapper.updateWork(vo);
	}

	@Override
	public void deleteWork(WorkVO vo) throws Exception {
		workMapper.deleteWork(vo);
	}

	@Override
	public void updateEmbedding(WorkVO vo) throws Exception {
		workMapper.updateEmbedding(vo);
	}

	@Override
	public List<String> selectGenreList() throws Exception {
		return workMapper.selectGenreList();
	}
}
