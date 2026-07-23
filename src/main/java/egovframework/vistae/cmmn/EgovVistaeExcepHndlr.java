package egovframework.vistae.cmmn;

import org.egovframe.rte.fdl.cmmn.exception.handler.ExceptionHandler;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public class EgovVistaeExcepHndlr implements ExceptionHandler {

	private static final Logger LOGGER = LoggerFactory.getLogger(EgovVistaeExcepHndlr.class);

	@Override
	public void occur(Exception ex, String packageName) {
		LOGGER.error("Exception occurred in {}", packageName, ex);
	}
}
