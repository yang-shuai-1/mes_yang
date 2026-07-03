package com.wangziyang.mes.system.controller.admin;


import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.system.entity.SysMenu;
import com.wangziyang.mes.system.entity.SysRole;
import com.wangziyang.mes.system.entity.SysRoleMenu;
import com.wangziyang.mes.system.request.SysRolePageReq;
import com.wangziyang.mes.system.service.ISysMenuService;
import com.wangziyang.mes.system.service.ISysRoleMenuService;
import com.wangziyang.mes.system.service.ISysRoleService;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * 角色管理控制器
 *
 * @author SongPeng
 * @since 2019-10-16
 */
@Controller("adminSysRoleController")
@RequestMapping("/admin/sys/role")
public class SysRoleController extends BaseController {

    @Autowired
    private ISysRoleService sysRoleService;

    @Autowired
    private ISysMenuService sysMenuService;

    @Autowired
    private ISysRoleMenuService sysRoleMenuService;

    // ==================== 页面跳转 ====================

    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "admin/system/role/list";
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SysRole record) {
        if (StringUtils.isNotEmpty(record.getId())) {
            SysRole result = sysRoleService.getById(record.getId());
            model.addAttribute("result", result);
            // 非管理员角色：从 sys_role_menu 反查所选菜单名
            if (!"admin".equals(result.getCode())) {
                String menuName = findTopMenuNameByRoleId(result.getId());
                model.addAttribute("selectedMenuName", menuName);
            }
        }
        return "admin/system/role/addOrUpdate";
    }

    // ==================== 数据接口 ====================

    @PostMapping("/page")
    @ResponseBody
    public Result page(SysRolePageReq req) {
        QueryWrapper qw = new QueryWrapper();
        if (StringUtils.isNotEmpty(req.getNameLike())) {
            qw.like("name", req.getNameLike());
        }
        if (StringUtils.isNotEmpty(req.getCodeLike())) {
            qw.like("code", req.getCodeLike());
        }
        qw.orderByDesc(req.getOrderBy());
        IPage result = sysRoleService.page(req, qw);
        return Result.success(result);
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    @Transactional(rollbackFor = Exception.class)
    public Result addOrUpdate(SysRole record,
                              @RequestParam(defaultValue = "0") String isAdmin,
                              @RequestParam(required = false) String menuName) {
        try {
            // 修复: 确保deleted字段值正确
            if (record.getDeleted() == null || "0".equals(record.getDeleted())) {
                record.setDeleted("01");
            } else if ("2".equals(record.getDeleted())) {
                record.setDeleted("02");
            }

            if ("1".equals(isAdmin)) {
                record.setCode("admin");
            }

            sysRoleService.saveOrUpdate(record);

            clearRoleMenus(record.getId());
            if ("1".equals(isAdmin)) {
                assignAllMenus(record.getId());
            } else if (StringUtils.isNotEmpty(menuName)) {
                assignMenuByName(record.getId(), menuName);
            }

            return Result.success(record.getId());
        } catch (Exception e) {
            // 回滚，返回具体错误信息
            String msg = e.getMessage();
            if (msg != null && msg.contains("Duplicate")) {
                return Result.failure("角色名称或编码已存在，请修改后重试");
            }
            return Result.failure("保存失败: " + (msg != null ? msg : "未知错误"));
        }
    }

    @PostMapping("/delete")
    @ResponseBody
    @Transactional(rollbackFor = Exception.class)
    public Result delete(@RequestParam String id) {
        clearRoleMenus(id);
        sysRoleService.removeById(id);
        return Result.success();
    }

    // ==================== 菜单分配 ====================

    private void assignAllMenus(String roleId) {
        List<SysMenu> allMenus = sysMenuService.list();
        for (SysMenu menu : allMenus) {
            SysRoleMenu rm = new SysRoleMenu();
            rm.setRoleId(roleId);
            rm.setMenuId(menu.getId());
            sysRoleMenuService.save(rm);
        }
    }

    private void assignMenuByName(String roleId, String keyword) {
        List<SysMenu> allMenus = sysMenuService.list();
        Map<String, List<SysMenu>> childrenMap = buildChildrenMap(allMenus);

        SysMenu matched = null;
        for (SysMenu menu : allMenus) {
            if (StringUtils.isNotEmpty(menu.getName()) && menu.getName().contains(keyword)) {
                matched = menu;
                break;
            }
        }
        if (matched == null) return;

        Set<String> ids = new HashSet<>();
        ids.add(matched.getId());
        collectDescendants(matched.getId(), childrenMap, ids);

        for (String id : ids) {
            SysRoleMenu rm = new SysRoleMenu();
            rm.setRoleId(roleId);
            rm.setMenuId(id);
            sysRoleMenuService.save(rm);
        }
    }

    // ==================== 辅助方法 ====================

    private String findTopMenuNameByRoleId(String roleId) {
        QueryWrapper<SysRoleMenu> qw = new QueryWrapper<>();
        qw.eq("role_id", roleId);
        List<SysRoleMenu> roleMenus = sysRoleMenuService.list(qw);
        if (roleMenus.isEmpty()) return null;

        List<SysMenu> allMenus = sysMenuService.list();
        Map<String, SysMenu> menuMap = new HashMap<>();
        for (SysMenu m : allMenus) {
            menuMap.put(m.getId(), m);
        }

        String currentId = roleMenus.get(0).getMenuId();
        while (currentId != null && !"0".equals(currentId)) {
            SysMenu menu = menuMap.get(currentId);
            if (menu == null) break;
            if ("0".equals(menu.getParentId())) {
                return menu.getName();
            }
            currentId = menu.getParentId();
        }
        return null;
    }

    private void clearRoleMenus(String roleId) {
        QueryWrapper<SysRoleMenu> qw = new QueryWrapper<>();
        qw.eq("role_id", roleId);
        sysRoleMenuService.remove(qw);
    }

    private Map<String, List<SysMenu>> buildChildrenMap(List<SysMenu> menus) {
        Map<String, List<SysMenu>> map = new HashMap<>();
        for (SysMenu menu : menus) {
            String pid = StringUtils.defaultIfEmpty(menu.getParentId(), "0");
            map.computeIfAbsent(pid, k -> new ArrayList<>()).add(menu);
        }
        return map;
    }

    private void collectDescendants(String parentId, Map<String, List<SysMenu>> childrenMap, Set<String> result) {
        List<SysMenu> children = childrenMap.getOrDefault(parentId, new ArrayList<>());
        for (SysMenu child : children) {
            result.add(child.getId());
            collectDescendants(child.getId(), childrenMap, result);
        }
    }
}