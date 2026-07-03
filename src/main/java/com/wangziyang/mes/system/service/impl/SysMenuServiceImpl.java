package com.wangziyang.mes.system.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.wangziyang.mes.common.util.TreeUtil;
import com.wangziyang.mes.system.dto.SysMenuDTO;
import com.wangziyang.mes.system.entity.SysMenu;
import com.wangziyang.mes.system.entity.SysUser;
import com.wangziyang.mes.system.mapper.SysMenuMapper;
import com.wangziyang.mes.system.service.ISysMenuService;
import com.wangziyang.mes.system.vo.TreeVO;
import org.apache.commons.lang3.StringUtils;
import org.apache.shiro.SecurityUtils;
import org.apache.shiro.subject.Subject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.Collectors;
import org.springframework.beans.BeanUtils;

/**
 * 菜单服务实现
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@Service
public class SysMenuServiceImpl extends ServiceImpl<SysMenuMapper, SysMenu> implements ISysMenuService {

    private static final Logger logger = LoggerFactory.getLogger(SysMenuServiceImpl.class);

    @Autowired
    private SysMenuMapper sysMenuMapper;

    @Override
    public List<SysMenuDTO> listByRoleId(String roleId) throws Exception {
        return sysMenuMapper.listByRoleId(roleId);
    }

    /**
     * 系统首页初始化菜单树数据
     * - admin 用户：显示全部菜单
     * - 普通用户：只显示其角色在 sys_role_menu 中有权限的菜单
     */
    @Override
    public Map<String, Object> listIndexMenuTree() throws Exception {
        Map<String, Object> result = new LinkedHashMap<>(4);

        // 获取当前用户
        SysUser currentUser = getCurrentUser();

        // 获取该用户有权限的菜单
        List<SysMenu> sysMenus;
        boolean isAdmin = currentUser != null
                && ("admin".equals(currentUser.getUsername())
                    || sysMenuMapper.countAdminRoleByUserId(currentUser.getId()) > 0);
        if (isAdmin) {
            // 系统管理员：显示全部菜单
            QueryWrapper<SysMenu> qw = new QueryWrapper<>();
            qw.orderBy(true, true, "sort_num");
            sysMenus = sysMenuMapper.selectList(qw);
        } else if (currentUser != null) {
            // 普通用户：只显示其角色授权的菜单
            sysMenus = sysMenuMapper.listByUserId(currentUser.getId());
            if (sysMenus == null) sysMenus = new ArrayList<>();

            // 补全祖先菜单，确保树结构完整
            sysMenus = fillAncestors(sysMenus);
        } else {
            // 未登录，返回空菜单
            logger.warn("listIndexMenuTree: no authenticated user, returning empty menu");
            sysMenus = new ArrayList<>();
        }

        // 构建通用信息
        Map<String, String> clearInfo = new HashMap<>(2);
        clearInfo.put("clearUrl", "json/clear.json");

        Map<String, String> homeInfo = new HashMap<>(4);
        homeInfo.put("name", "首页");
        homeInfo.put("icon", "fa fa-home");
        homeInfo.put("url", "admin/welcome-ui");

        Map<String, String> logoInfo = new HashMap<>(4);
        logoInfo.put("name", "黑科制造MES");
        logoInfo.put("image", "/image/logo.png");
        logoInfo.put("url", "");

        result.put("clearInfo", clearInfo);
        result.put("homeInfo", homeInfo);
        result.put("logoInfo", logoInfo);
        result.put("menuInfo", buildMenuInfo(sysMenus));
        return result;
    }

    @Override
    public Map<String, Object> listIndexMenuSearchTree(String menuName) throws Exception {
        Map<String, Object> result = new LinkedHashMap<>(4);
        SysUser currentUser = getCurrentUser();
        List<SysMenu> sysMenus;
        boolean isAdmin = currentUser != null
                && ("admin".equals(currentUser.getUsername())
                    || sysMenuMapper.countAdminRoleByUserId(currentUser.getId()) > 0);
        if (isAdmin) {
            sysMenus = sysMenuMapper.listBySearchByName(menuName);
        } else if (currentUser != null) {
            sysMenus = sysMenuMapper.listByUserId(currentUser.getId());
            if (sysMenus == null) {
                sysMenus = new ArrayList<>();
            }
            sysMenus = filterSearchMenus(fillAncestors(sysMenus), menuName);
        } else {
            sysMenus = new ArrayList<>();
        }
        result.put("menuInfo", buildMenuInfo(sysMenus));
        return result;
    }

    @Override
    public List<TreeVO<SysMenu>> listMenuTree() throws Exception {
        List<TreeVO<SysMenu>> menus = new ArrayList<>();
        List<SysMenu> sysMenus = sysMenuMapper.selectList(null);
        for (SysMenu m : sysMenus) {
            TreeVO<SysMenu> tree = new TreeVO<>();
            tree.setId(m.getId());
            tree.setPid(m.getParentId());
            tree.setCode(m.getCode());
            tree.setName(m.getName());
            tree.setUrl(m.getUrl());
            tree.setIcon(m.getIcon());
            tree.setType(m.getType());
            tree.setPermission(m.getPermission());
            menus.add(tree);
        }
        return TreeUtil.buildList(menus, "0");
    }

    @Override
    public List<SysMenuDTO> listAllMenus() {
        List<SysMenu> sysMenus = sysMenuMapper.selectList(null);
        return sysMenus.stream().map(m -> {
            SysMenuDTO dto = new SysMenuDTO();
            BeanUtils.copyProperties(m, dto);
            return dto;
        }).collect(Collectors.toList());
    }

    // ==================== 私有辅助方法 ====================

    /**
     * 获取当前登录用户
     */
    private SysUser getCurrentUser() {
        try {
            Subject subject = SecurityUtils.getSubject();
            if (subject != null && subject.getPrincipal() instanceof SysUser) {
                return (SysUser) subject.getPrincipal();
            }
        } catch (Exception e) {
            logger.warn("getCurrentUser failed: {}", e.getMessage());
        }
        return null;
    }

    private Map<String, Object> buildMenuInfo(List<SysMenu> sysMenus) {
        Map<String, Object> menuInfo = new LinkedHashMap<>(8);
        List<TreeVO<SysMenu>> menus = new ArrayList<>();
        for (SysMenu m : sysMenus) {
            TreeVO<SysMenu> tree = new TreeVO<>();
            tree.setId(m.getId());
            tree.setPid(m.getParentId());
            tree.setCode(StringUtils.defaultIfEmpty(m.getCode(), m.getId()));
            tree.setName(m.getName());
            tree.setUrl(m.getUrl());
            tree.setIcon(m.getIcon());
            tree.setType(m.getType());
            tree.setPermission(m.getPermission());
            tree.setTarget("_self");
            menus.add(tree);
        }
        List<TreeVO<SysMenu>> treeVOS = TreeUtil.buildList(menus, "0");
        for (TreeVO<SysMenu> mTree : treeVOS) {
            menuInfo.put(StringUtils.defaultIfEmpty(mTree.getCode(), mTree.getId()), mTree);
        }
        return menuInfo;
    }

    private List<SysMenu> filterSearchMenus(List<SysMenu> menus, String menuName) {
        if (StringUtils.isBlank(menuName)) {
            return menus;
        }
        Map<String, SysMenu> menuMap = new HashMap<>();
        Set<String> keepIds = new HashSet<>();
        for (SysMenu menu : menus) {
            menuMap.put(menu.getId(), menu);
        }
        for (SysMenu menu : menus) {
            if (StringUtils.containsIgnoreCase(menu.getName(), menuName)) {
                String currentId = menu.getId();
                while (StringUtils.isNotEmpty(currentId) && !"0".equals(currentId)) {
                    SysMenu current = menuMap.get(currentId);
                    if (current == null) {
                        break;
                    }
                    keepIds.add(current.getId());
                    currentId = current.getParentId();
                }
            }
        }
        List<SysMenu> result = new ArrayList<>();
        for (SysMenu menu : menus) {
            if (keepIds.contains(menu.getId())) {
                result.add(menu);
            }
        }
        return result;
    }

    /**
     * 补全祖先菜单，使菜单树结构完整
     * 即使 sys_role_menu 中只有叶子节点，也能通过追溯 parent_id 补全整条祖先链
     */
    private List<SysMenu> fillAncestors(List<SysMenu> menus) {
        if (menus.isEmpty()) return menus;

        // 加载全部菜单
        QueryWrapper<SysMenu> sortQw = new QueryWrapper<>();
        sortQw.orderByAsc("sort_num");
        List<SysMenu> allMenus = sysMenuMapper.selectList(sortQw);
        Map<String, SysMenu> allMenuMap = new HashMap<>();
        for (SysMenu m : allMenus) {
            allMenuMap.put(m.getId(), m);
        }

        // 收集已有菜单ID + 补全祖先
        Set<String> menuIds = new HashSet<>();
        for (SysMenu m : menus) {
            menuIds.add(m.getId());
        }

        // 循环追溯祖先直到没有新增
        boolean changed = true;
        while (changed) {
            changed = false;
            Set<String> toAdd = new HashSet<>();
            for (String id : menuIds) {
                SysMenu menu = allMenuMap.get(id);
                if (menu != null && menu.getParentId() != null
                        && !"0".equals(menu.getParentId())
                        && !menuIds.contains(menu.getParentId())) {
                    toAdd.add(menu.getParentId());
                }
            }
            if (!toAdd.isEmpty()) {
                menuIds.addAll(toAdd);
                changed = true;
            }
        }

        // 重建菜单列表
        List<SysMenu> result = new ArrayList<>();
        for (SysMenu m : allMenus) {
            if (menuIds.contains(m.getId())) {
                result.add(m);
            }
        }
        return result;
    }
}
