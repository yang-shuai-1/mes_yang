package com.wangziyang.mes.basedata.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.wangziyang.mes.basedata.entity.SpTeam;
import com.wangziyang.mes.basedata.entity.SpTeamUser;
import com.wangziyang.mes.basedata.service.ISpTeamService;
import com.wangziyang.mes.basedata.service.ISpTeamUserService;
import com.wangziyang.mes.common.BaseController;
import com.wangziyang.mes.common.Result;
import com.wangziyang.mes.common.BasePageReq;
import com.wangziyang.mes.system.entity.SysDepartment;
import com.wangziyang.mes.system.entity.SysUser;
import com.wangziyang.mes.system.service.ISysDepartmentService;
import com.wangziyang.mes.system.service.ISysUserService;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

/**
 * 班组管理控制器
 */
@Controller
@RequestMapping("/basedata/team")
public class SpTeamController extends BaseController {

    @Autowired
    private ISpTeamService spTeamService;

    @Autowired
    private ISpTeamUserService spTeamUserService;

    @Autowired
    private ISysUserService sysUserService;

    @Autowired
    private ISysDepartmentService sysDepartmentService;

    @GetMapping("/list-ui")
    public String listUI() {
        return "basedata/team/list";
    }

    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req,
            @RequestParam(required = false) String teamCode,
            @RequestParam(required = false) String teamName) {
        QueryWrapper<SpTeam> qw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(teamCode)) qw.like("team_code", teamCode);
        if (StringUtils.isNotEmpty(teamName)) qw.like("team_name", teamName);
        qw.orderByAsc("team_code");
        IPage<SpTeam> result = spTeamService.page(req, qw);
        return Result.success(result);
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SpTeam record) {
        if (StringUtils.isNotEmpty(record.getId())) {
            SpTeam result = spTeamService.getById(record.getId());
            model.addAttribute("result", result);
        }
        return "basedata/team/addOrUpdate";
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpTeam record) {
        spTeamService.saveOrUpdate(record);
        return Result.success(record.getId());
    }

    @PostMapping("/delete")
    @ResponseBody
    public Result delete(String id) {
        spTeamService.removeById(id);
        return Result.success();
    }

    /** 班组员工管理 - 查询班组下用户 */
    @GetMapping("/team-user-ui")
    public String teamUserUI(Model model, String teamId) {
        model.addAttribute("teamId", teamId);
        return "basedata/team/teamUser";
    }

    @PostMapping("/team-user/page")
    @ResponseBody
    public Result teamUserPage(BasePageReq req, String teamId) {
        QueryWrapper<SpTeamUser> qw = new QueryWrapper<>();
        qw.eq("team_id", teamId);
        IPage<SpTeamUser> result = spTeamUserService.page(req, qw);
        // 补充用户姓名和部门
        for (SpTeamUser tu : result.getRecords()) {
            if (tu.getUserId() != null) {
                SysUser u = sysUserService.getById(tu.getUserId());
                if (u != null) {
                    tu.setUserCode((u.getUsername() != null ? u.getUsername() : "") + "|" + (u.getName() != null ? u.getName() : ""));
                }
            }
        }
        return Result.success(result);
    }

    @PostMapping("/team-user/add")
    @ResponseBody
    public Result addTeamUser(SpTeamUser record) {
        spTeamUserService.save(record);
        return Result.success();
    }

    @PostMapping("/team-user/delete")
    @ResponseBody
    public Result deleteTeamUser(String id) {
        spTeamUserService.removeById(id);
        return Result.success();
    }

    /** 部门-用户树(供班组选择员工) */
    @GetMapping("/dept-user-tree")
    @ResponseBody
    public Result deptUserTree(@RequestParam(required = false) String teamId) {
        List<Map<String, Object>> treeData = new java.util.ArrayList<>();
        // 查询所有部门
        List<com.wangziyang.mes.system.entity.SysDepartment> depts =
            new java.util.ArrayList<>();
        try {
            depts = sysDepartmentService.list();
        } catch (Exception e) { depts = new java.util.ArrayList<>(); }

        // 查询已有班组员工
        java.util.Set<String> existingUserIds = new java.util.HashSet<>();
        if (StringUtils.isNotEmpty(teamId)) {
            QueryWrapper<SpTeamUser> qw = new QueryWrapper<>();
            qw.eq("team_id", teamId);
            List<SpTeamUser> existing = spTeamUserService.list(qw);
            for (SpTeamUser tu : existing) {
                if (tu.getUserId() != null) existingUserIds.add(tu.getUserId());
            }
        }

        // 查询所有用户
        List<SysUser> allUsers = sysUserService.list();
        java.util.Map<String, java.util.List<SysUser>> deptUsers = new java.util.HashMap<>();
        for (SysUser u : allUsers) {
            String dept = (u.getDeptId() != null && !u.getDeptId().isEmpty()) ? u.getDeptId() : "未分配部门";
            deptUsers.computeIfAbsent(dept, k -> new java.util.ArrayList<>()).add(u);
        }

        // 构建树
        for (String dept : deptUsers.keySet()) {
            Map<String, Object> deptNode = new java.util.HashMap<>();
            deptNode.put("title", dept);
            deptNode.put("spread", true);
            deptNode.put("type", "dept");
            java.util.List<Map<String, Object>> children = new java.util.ArrayList<>();
            for (SysUser u : deptUsers.get(dept)) {
                Map<String, Object> userNode = new java.util.HashMap<>();
                userNode.put("title", u.getName() + " (" + u.getUsername() + ")" +
                    (existingUserIds.contains(u.getId()) ? " [已加入]" : ""));
                userNode.put("type", "user");
                userNode.put("userId", u.getId());
                userNode.put("username", u.getUsername());
                userNode.put("spread", false);
                children.add(userNode);
            }
            deptNode.put("children", children);
            treeData.add(deptNode);
        }
        return Result.success(treeData);
    }

    /** 用户选择页面 */
    @GetMapping("/user-select-ui")
    public String userSelectUI(Model model, String teamId) {
        model.addAttribute("teamId", teamId);
        // 查询当前班组已有的用户
        QueryWrapper<SpTeamUser> qw = new QueryWrapper<>();
        qw.eq("team_id", teamId);
        List<SpTeamUser> existing = spTeamUserService.list(qw);
        List<String> existingUserIds = new java.util.ArrayList<>();
        for (SpTeamUser tu : existing) {
            if (tu.getUserId() != null) existingUserIds.add(tu.getUserId());
        }
        model.addAttribute("existingUserIds", existingUserIds);
        return "basedata/team/userSelect";
    }

    /** 查询所有班组列表(供加工单元绑定选择) */
    @GetMapping("/list-all")
    @ResponseBody
    public Result listAll() {
        java.util.List<java.util.Map<String, String>> result = new java.util.ArrayList<>();
        for (SpTeam t : spTeamService.list()) {
            java.util.Map<String, String> m = new java.util.HashMap<>();
            m.put("id", t.getId());
            m.put("teamCode", t.getTeamCode());
            m.put("teamName", t.getTeamName());
            result.add(m);
        }
        return Result.success(result);
    }

    /** 查询所有用户列表(供班组选择) */
    @GetMapping("/list-all-users")
    @ResponseBody
    public Result listAllUsers() {
        List<SysUser> users = sysUserService.list();
        List<java.util.Map<String, String>> result = new java.util.ArrayList<>();
        for (SysUser u : users) {
            java.util.Map<String, String> m = new java.util.HashMap<>();
            m.put("id", u.getId());
            m.put("username", u.getUsername());
            m.put("name", u.getName());
            result.add(m);
        }
        return Result.success(result);
    }
}
