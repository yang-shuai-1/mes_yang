package com.wangziyang.mes.system.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.wangziyang.mes.system.dto.SysMenuDTO;
import com.wangziyang.mes.system.entity.SysMenu;

import java.util.List;

/**
 * <p>
 * Mapper 接口
 * </p>
 *
 * @author SongPeng
 * @since 2019-10-16
 */
public interface SysMenuMapper extends BaseMapper<SysMenu> {

    /**
     * 根据角色id查询菜单列表
     *
     * @param roleId
     * @return
     * @throws Exception
     */
    List<SysMenuDTO> listByRoleId(String roleId) throws Exception;

    /**
     * 根据用户输入的菜单名称 模糊匹配
     *
     * @param menuName 菜单名称
     * @return 用户结果
     * @throws Exception 异常
     */
    List<SysMenu> listBySearchByName(String menuName) throws Exception;

    /**
     * 根据用户ID查询其有权访问的菜单列表
     *
     * @param userId 用户ID
     * @return 菜单列表
     */
    List<SysMenu> listByUserId(String userId);

    /**
     * 查询全部菜单（返回 DTO）
     */
    List<SysMenuDTO> listAllDTO();

    /**
     * 检查用户是否拥有系统管理员角色（code = 'admin'）
     */
    int countAdminRoleByUserId(String userId);
}
