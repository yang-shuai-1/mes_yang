package com.wangziyang.mes.basedata.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.basedata.entity.SpTeamUser;
import com.wangziyang.mes.basedata.mapper.SpTeamUserMapper;
import com.wangziyang.mes.basedata.service.ISpTeamUserService;
import org.springframework.stereotype.Service;

/**
 * 班组-用户关联 Service实现
 */
@Service
public class SpTeamUserServiceImpl extends ServiceImpl<SpTeamUserMapper, SpTeamUser> implements ISpTeamUserService {
}
