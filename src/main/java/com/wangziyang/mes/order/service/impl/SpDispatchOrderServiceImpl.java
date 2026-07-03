package com.wangziyang.mes.order.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.order.entity.SpDispatchOrder;
import com.wangziyang.mes.order.mapper.SpDispatchOrderMapper;
import com.wangziyang.mes.order.service.ISpDispatchOrderService;
import org.springframework.stereotype.Service;

@Service
public class SpDispatchOrderServiceImpl extends ServiceImpl<SpDispatchOrderMapper, SpDispatchOrder> implements ISpDispatchOrderService {
}
