package com.wangziyang.mes.technology.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.technology.entity.SpOperContent;
import com.wangziyang.mes.technology.mapper.SpOperContentMapper;
import com.wangziyang.mes.technology.service.ISpOperContentService;
import org.springframework.stereotype.Service;

/**
 * 工艺内容编制(SOP) Service实现
 */
@Service
public class SpOperContentServiceImpl extends ServiceImpl<SpOperContentMapper, SpOperContent> implements ISpOperContentService {
}
