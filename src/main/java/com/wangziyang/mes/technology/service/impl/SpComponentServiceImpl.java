package com.wangziyang.mes.technology.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.technology.entity.SpComponent;
import com.wangziyang.mes.technology.mapper.SpComponentMapper;
import com.wangziyang.mes.technology.service.ISpComponentService;
import org.springframework.stereotype.Service;

@Service
public class SpComponentServiceImpl extends ServiceImpl<SpComponentMapper, SpComponent> implements ISpComponentService {
}
