package com.wangziyang.mes.system.service.impl;

import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.system.dto.SysMenuDTO;
import com.wangziyang.mes.system.dto.SysRoleDTO;
import com.wangziyang.mes.system.dto.SysUserDTO;
import com.wangziyang.mes.system.entity.SysUser;
import com.wangziyang.mes.system.mapper.SysUserMapper;
import com.wangziyang.mes.system.service.ISysMenuService;
import com.wangziyang.mes.system.service.ISysRoleService;
import com.wangziyang.mes.system.service.ISysUserService;
import org.apache.commons.collections.CollectionUtils;
import org.apache.commons.lang3.StringUtils;
import org.apache.shiro.crypto.hash.Md5Hash;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

/**
 * <p>
 * 服务实现类
 * </p>
 *
 * @author wangziyang songpeng
 * @since 2019-10-15
 */
@Service
public class SysUserServiceImpl extends ServiceImpl<SysUserMapper, SysUser> implements ISysUserService {

    @Autowired
    private SysUserMapper sysUserMapper;

    @Autowired
    private ISysMenuService sysMenuService;

    @Autowired
    private ISysRoleService sysRoleService;

    /**
     * 保存
     *
     * @param record 用户信息
     * @throws Exception 异常
     */
    @Transactional(rollbackFor = Exception.class)
    @Override
    public void save(SysUserDTO record) throws Exception {
        // 必填字段默认值
        if (record.getMobile() == null || record.getMobile().isEmpty()) {
            record.setMobile("138" + System.currentTimeMillis() % 100000000);
        }
        if (record.getSex() == null || record.getSex().isEmpty()) {
            record.setSex("1");
        }
        // 空字符串无法写入datetime列，需置为null
        if (record.getBirthday() != null && record.getBirthday().trim().isEmpty()) {
            record.setBirthday(null);
        }
        //MD5算法计算3次，密码为空时默认使用123456
        String pwd = (record.getPassword() == null || record.getPassword().isEmpty())
                ? "123456" : record.getPassword();
        String result = new Md5Hash(pwd, record.getUsername(), 3).toString();
        record.setPassword(result);
        sysUserMapper.insert(record);
        sysRoleService.rebuild(record);
    }

    /**
     * 更新
     *
     * @param record 用户信息
     * @throws Exception 异常
     */
    @Transactional(rollbackFor = Exception.class)
    @Override
    public void update(SysUserDTO record) throws Exception {
        // 空字符串无法写入datetime列，需置为null
        if (record.getBirthday() != null && record.getBirthday().trim().isEmpty()) {
            record.setBirthday(null);
        }
        // 如果密码不为空，重新加密；为空则保留原密码
        if (record.getPassword() != null && !record.getPassword().trim().isEmpty()) {
            String result = new Md5Hash(record.getPassword(), record.getUsername(), 3).toString();
            record.setPassword(result);
        } else {
            // 保留原密码
            SysUser existing = sysUserMapper.selectById(record.getId());
            if (existing != null) {
                record.setPassword(existing.getPassword());
            }
        }
        sysUserMapper.updateById(record);
        sysRoleService.rebuild(record);
    }

    /**
     * 获取用户角色菜单
     *
     * @param username
     * @return
     * @throws Exception
     */
    @Override
    public SysUserDTO getUserAndRoleAndMenuByUsername(String username) throws Exception {
        SysUserDTO result = sysUserMapper.selectUserAndRoleByUsername(username);
        if (result == null) {
            return null;
        }
        // 检查是否为系统管理员（任一角色 code 为 "admin"）
        boolean isAdminUser = "admin".equals(username)
                || (result.getSysRoleDTOs() != null && result.getSysRoleDTOs().stream()
                    .anyMatch(r -> r != null && "admin".equals(r.getCode())));
        if (CollectionUtils.isNotEmpty(result.getSysRoleDTOs())) {
            for (SysRoleDTO rDto : result.getSysRoleDTOs()) {
                if (rDto == null || StringUtils.isEmpty(rDto.getId())) {
                    continue;
                }
                List<SysMenuDTO> menus;
                if (isAdminUser) {
                    menus = sysMenuService.listAllMenus();
                } else {
                    menus = sysMenuService.listByRoleId(rDto.getId());
                }
                rDto.setSysMenuDtos(menus);
            }
        }
        return result;
    }

}
