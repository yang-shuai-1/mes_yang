package com.wangziyang.mes.order.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.order.entity.SpInboundOrder;
import com.wangziyang.mes.order.mapper.SpInboundOrderMapper;
import com.wangziyang.mes.order.service.ISpInboundOrderService;
import org.springframework.stereotype.Service;

@Service
public class SpInboundOrderServiceImpl extends ServiceImpl<SpInboundOrderMapper, SpInboundOrder> implements ISpInboundOrderService {
}
