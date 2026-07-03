# 黑科制造MES系统 — 实验报告

---

## 1 项目概述与现场调研

### 1.1 项目背景

随着工业4.0和中国制造2025战略的推进，制造执行系统（MES）成为连接企业ERP与车间自动化的核心桥梁。本项目"黑科制造MES系统"以台式电脑主机（物料编码：M000003）为典型产品，围绕**资源分配管理、BOM与组件数据管理、工艺设计管理、质量活动准备、订单生产计划管理、物料准备与配送管理、作业派工管理**七大模块，构建了一套完整的制造执行管理平台。

### 1.2 技术选型

| 层级 | 技术 |
|------|------|
| 后端框架 | Spring Boot 2.1.7 |
| ORM框架 | MyBatis-Plus 3.1.2 |
| 数据库 | MySQL 8.0 + Druid连接池 |
| 缓存 | Redis + Jedis |
| 模板引擎 | Freemarker |
| 前端框架 | Layui 2.x |
| 安全框架 | Apache Shiro |
| 3D可视化 | Three.js |
| API文档 | Swagger |
| 工具库 | Hutool |

### 1.3 项目结构

```
mes/
├── src/main/java/com/wangziyang/mes/
│   ├── basedata/           # 基础数据管理（资源分配）
│   │   ├── controller/     # 班组/设备/物料/库房/加工单元/质检
│   │   └── common/         # 公共字典/表管理
│   ├── technology/         # 工艺技术管理
│   │   └── controller/     # BOM/工序/工艺流程/零部件/工艺查询
│   ├── order/              # 订单生产管理
│   │   └── controller/     # 订单/计划/MRP/入库/出库/派工
│   ├── system/             # 系统管理
│   │   └── controller/admin/  # 用户/角色/菜单/部门/字典
│   ├── digitization/       # 数字化大屏
│   ├── dst/                # 数字仿真(Three.js 3D)
│   └── common/             # 公共基类/工具类
└── src/main/resources/
    ├── templates/          # Freemarker模板（38个页面）
    ├── static/js/          # JavaScript模块
    └── mapper/             # MyBatis XML映射
```

---

## 2 系统需求分析

### 2.1 功能模块划分

根据7份PDF需求文档分析，系统按以下顺序实施：

| 序号 | 模块 | 核心功能 |
|------|------|----------|
| 1 | 资源分配管理 | 角色权限、班组员工、编组设备、加工单元、物料信息、库房库位 |
| 2 | BOM与组件数据管理 | 零部件定义、产品BOM管理 |
| 3 | 工艺设计管理 | 工序信息定义、工艺流程管理、工艺内容编制、产品工艺查询 |
| 4 | 质量活动准备 | 质检标准定义 |
| 5 | 订单生产计划管理 | 订单创建、MRP运算、计划下发 |
| 6 | 物料准备与配送 | 计划入库、配套出库 |
| 7 | 作业派工管理 | 人员派工、设备派工 |

### 2.2 关键业务数据编码

| 数据项 | 编码示例 | 说明 |
|--------|----------|------|
| 物料 | M000003 | 台式电脑主机 |
| 加工单元 | PU-2 | 电脑组装单元 |
| 班组 | BZ001 | 生产作业班组1 |
| BOM | BOM-2020-001 | BOM编号规则 |
| 工序 | GX000002 | 主板组装作业工序 |

---

## 3 系统总体架构设计

### 3.1 架构图

```
┌─────────────────────────────────────────────────┐
│                   Layui 前端                      │
│  (Freemarker模板 + jQuery + Three.js 3D)         │
├─────────────────────────────────────────────────┤
│              Spring Boot 2.1.7                   │
│  ┌──────────┬──────────┬──────────────────┐     │
│  │ Controller│  Service │  Mapper(MyBatis+)│     │
│  └──────────┴──────────┴──────────────────┘     │
├─────────────────────────────────────────────────┤
│          Apache Shiro (权限控制)                  │
├─────────────────────────────────────────────────┤
│     MySQL 8.0 + Druid  |  Redis  |  Three.js    │
└─────────────────────────────────────────────────┘
```

### 3.2 核心设计模式

- **BaseEntity**: 所有实体继承，包含id、createTime、updateTime等通用字段，使用雪花算法生成主键
- **BaseController**: 控制器基类
- **BasePageReq**: 分页请求基类，继承MyBatis-Plus Page
- **Result<T>**: 统一响应格式 `{code: 0, msg: "操作成功", data: ...}`
- **spLayer**: 自定义弹出层组件，封装layui layer，实现表单提交+自动关闭弹窗
- **spTable**: 自定义表格组件，统一分页参数和响应解析

---

## 4 系统模块开发实现

### 4.1 角色管理（权限完善）

**功能概述**：依托RBAC权限模型，完成系统角色全生命周期管理与菜单权限分配。

**数据库表**：`sp_sys_role`、`sp_sys_menu`、`sp_sys_role_menu`

**实现文件**：
- 控制器：`SysRoleController.java`（`/admin/sys/role`）
- 列表页：`admin/system/role/list.ftl`
- 编辑页：`admin/system/role/addOrUpdate.ftl`
- 权限分配页：`admin/system/role/assignPermission.ftl`

**核心设计思路**：
1. **基础角色管理**：实现角色信息新增、编辑、删除、查询，维护角色名称、编码、状态等基础字段；支持系统管理员标识，管理员角色自动获得全部菜单权限
2. **菜单权限分配**：使用Layui Tree组件加载系统全部菜单，支持勾选分配权限；前端通过`scanChecked`递归收集所有勾选节点提交后端
3. **数据处理逻辑**：更新角色权限时，先删除历史角色-菜单关联数据，再批量新增关联关系；自动补全菜单祖先节点，保证权限树形结构完整，避免权限失效
4. **动态权限过滤**：用户登录后，系统根据所属角色动态过滤左侧菜单，仅展示已授权功能；通过`sp_sys_user_role`→`sp_sys_role_menu`联表查询，并补全祖先菜单确保侧边栏树结构完整

**界面截图**：

（角色列表页 — 含权限/编辑/删除操作按钮）

（权限分配页 — Layui Tree组件展示全部菜单树，勾选分配权限）

**核心代码**（SysRoleController — 完整权限管理）：

```java
@Controller("adminSysRoleController")
@RequestMapping("/admin/sys/role")
public class SysRoleController extends BaseController {

    @Autowired private ISysRoleService sysRoleService;
    @Autowired private ISysMenuService sysMenuService;
    @Autowired private ISysRoleMenuService sysRoleMenuService;

    // ==================== 页面跳转 ====================

    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "admin/system/role/list";
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SysRole record) {
        if (StringUtils.isNotEmpty(record.getId())) {
            model.addAttribute("result", sysRoleService.getById(record.getId()));
        }
        return "admin/system/role/addOrUpdate";
    }

    /** 权限分配页面 — 树形勾选组件 */
    @GetMapping("/assign-permission-ui")
    public String assignPermissionUI(Model model, @RequestParam String roleId) {
        model.addAttribute("role", sysRoleService.getById(roleId));
        return "admin/system/role/assignPermission";
    }

    // ==================== 数据接口 ====================

    @PostMapping("/page")
    @ResponseBody
    public Result page(SysRolePageReq req) {
        QueryWrapper qw = new QueryWrapper();
        if (StringUtils.isNotEmpty(req.getNameLike())) qw.like("name", req.getNameLike());
        if (StringUtils.isNotEmpty(req.getCodeLike())) qw.like("code", req.getCodeLike());
        qw.orderByDesc(req.getOrderBy());
        return Result.success(sysRoleService.page(req, qw));
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    @Transactional(rollbackFor = Exception.class)
    public Result addOrUpdate(SysRole record,
            @RequestParam(defaultValue = "0") String isAdmin) {
        if ("1".equals(isAdmin)) record.setCode("admin");
        sysRoleService.saveOrUpdate(record);
        if ("1".equals(isAdmin)) {
            clearRoleMenus(record.getId());
            assignAllMenus(record.getId());
        }
        return Result.success(record.getId());
    }

    @PostMapping("/delete")
    @ResponseBody
    @Transactional(rollbackFor = Exception.class)
    public Result delete(@RequestParam String id) {
        clearRoleMenus(id);
        sysRoleService.removeById(id);
        return Result.success();
    }

    // ==================== 权限树接口 ====================

    /** 获取全部菜单树，标记该角色已分配的菜单为 checked */
    @GetMapping("/menu-tree")
    @ResponseBody
    public Result menuTree(String roleId) {
        List<SysMenu> allMenus = sysMenuService.list();
        Set<String> checkedIds = new HashSet<>();
        if (StringUtils.isNotEmpty(roleId)) {
            QueryWrapper<SysRoleMenu> qw = new QueryWrapper<>();
            qw.eq("role_id", roleId);
            List<SysRoleMenu> roleMenus = sysRoleMenuService.list(qw);
            // 角色无权限数据时根据描述自动分配默认权限
            if (roleMenus.isEmpty()) {
                SysRole role = sysRoleService.getById(roleId);
                if (role != null && StringUtils.isNotEmpty(role.getDescr())) {
                    assignDefaultMenus(roleId, role.getDescr());
                    roleMenus = sysRoleMenuService.list(qw);
                }
            }
            for (SysRoleMenu rm : roleMenus) checkedIds.add(rm.getMenuId());
        }
        // 构建扁平节点列表（前端自行组装树结构）
        List<Map<String, Object>> nodes = new ArrayList<>();
        for (SysMenu m : allMenus) {
            Map<String, Object> node = new HashMap<>();
            node.put("id", m.getId()); node.put("name", m.getName());
            node.put("pid", m.getParentId()); node.put("spread", true);
            if (checkedIds.contains(m.getId())) node.put("checked", true);
            nodes.add(node);
        }
        return Result.success(nodes);
    }

    /** 保存角色-菜单关联（删除旧关联→收集菜单ID含祖先→批量插入） */
    @PostMapping("/save-menu")
    @ResponseBody
    @Transactional(rollbackFor = Exception.class)
    public Result saveMenu(@RequestParam String roleId,
            @RequestParam(required = false) String menuIds) {
        sysRoleMenuService.remove(
            new QueryWrapper<SysRoleMenu>().eq("role_id", roleId));
        Set<String> allIds = new HashSet<>();
        if (StringUtils.isNotEmpty(menuIds)) {
            List<SysMenu> allMenus = sysMenuService.list();
            Map<String, SysMenu> menuMap = new HashMap<>();
            for (SysMenu m : allMenus) menuMap.put(m.getId(), m);
            for (String id : menuIds.split(",")) {
                if (StringUtils.isEmpty(id)) continue;
                allIds.add(id.trim());
                String currentId = id.trim();
                while (currentId != null && !"0".equals(currentId)) {
                    SysMenu menu = menuMap.get(currentId);
                    if (menu != null && !"0".equals(menu.getParentId()))
                        allIds.add(menu.getParentId());
                    currentId = (menu != null) ? menu.getParentId() : null;
                }
            }
        }
        for (String menuId : allIds) {
            SysRoleMenu rm = new SysRoleMenu();
            rm.setRoleId(roleId); rm.setMenuId(menuId);
            sysRoleMenuService.save(rm);
        }
        return Result.success();
    }
}
```

**SysMenuServiceImpl — 动态权限过滤**：

```java
@Override
public Map<String, Object> listIndexMenuTree() throws Exception {
    SysUser currentUser = getCurrentUser();
    List<SysMenu> sysMenus;
    boolean isAdmin = currentUser != null
        && ("admin".equals(currentUser.getUsername())
            || sysMenuMapper.countAdminRoleByUserId(currentUser.getId()) > 0);
    if (isAdmin) {
        // 系统管理员：显示全部菜单
        sysMenus = sysMenuMapper.selectList(
            new QueryWrapper<SysMenu>().orderBy(true, true, "sort_num"));
    } else if (currentUser != null) {
        // 普通用户：仅查询 sys_role_menu 中授权的菜单
        sysMenus = sysMenuMapper.listByUserId(currentUser.getId());
        if (sysMenus == null) sysMenus = new ArrayList<>();
        sysMenus = fillAncestors(sysMenus);  // 补全祖先确保树结构完整
    } else {
        sysMenus = new ArrayList<>();  // 未登录返回空
    }
    // ... 构建菜单树返回前端
}
```

---

### 4.2 班组员工定义

**功能概述**：管理生产班组及其成员，支持部门-用户树形选择员工加入班组。

**数据库表**：`sp_team`、`sp_team_user`

**实现文件**：
- 控制器：`SpTeamController.java`（`/basedata/team`）
- 列表页：`basedata/team/list.ftl`
- 编辑页：`basedata/team/addOrUpdate.ftl`
- 员工管理页：`basedata/team/teamUser.ftl`
- 员工选择页：`basedata/team/userSelect.ftl`

**核心设计思路**：
1. **班组CRUD**：维护班组代码、名称、描述及状态（正常/禁用）
2. **班组员工管理**：主从表设计，班组为父表、班组-员工为子表
3. **员工选择**：以部门-用户树展示（查询全部部门→组织用户到对应部门→标记已加入员工），支持多选勾选
4. **批量添加**：前端收集选中员工列表，循环调用`/basedata/team/team-user/add`同步添加
5. **去重保护**：树中已加入员工标记为"[已加入]"

**核心代码**（SpTeamController.deptUserTree）：
```java
@GetMapping("/dept-user-tree")
public Result deptUserTree(String teamId) {
    // 查询所有部门、所有用户、已有班组员工
    List<SysDepartment> depts = sysDepartmentService.list();
    List<SysUser> allUsers = sysUserService.list();
    Set<String> existingIds = new HashSet<>(); // 从sp_team_user查询
    // 按部门组织用户
    Map<String, List<SysUser>> deptUsers = new HashMap<>();
    for (SysUser u : allUsers) {
        String dept = u.getDeptId() != null ? u.getDeptId() : "未分配部门";
        deptUsers.computeIfAbsent(dept, k -> new ArrayList<>()).add(u);
    }
    // 构建树节点
    for (String dept : deptUsers.keySet()) {
        Map<String, Object> deptNode = new HashMap<>();
        deptNode.put("title", dept);
        deptNode.put("type", "dept");
        for (SysUser u : deptUsers.get(dept)) {
            Map<String, Object> userNode = new HashMap<>();
            userNode.put("title", u.getName() + " (" + u.getUsername() + ")"
                + (existingIds.contains(u.getId()) ? " [已加入]" : ""));
            userNode.put("userId", u.getId());
            deptNode.get("children").add(userNode);
        }
        treeData.add(deptNode);
    }
    return Result.success(treeData);
}
```

---

### 4.3 编组设备定义

**功能概述**：管理设备编组及其下属设备，支持主从表联动选择。

**数据库表**：`sp_equipment_group`、`sp_equipment_group_item`

**实现文件**：
- 控制器：`SpEquipmentGroupController.java`（`/basedata/equipment-group`）
- 页面：`basedata/equipmentGroup/list.ftl`、`addOrUpdate.ftl`、`equipSelect.ftl`

**核心设计思路**：
1. **主从表联动**：上方编组表（单选行）→ 下方设备表（根据选中编组ID加载）
2. **Toggle交互**：点击已选中编组行取消选中，清空下方设备表
3. **设备选择**：弹窗选择设备→保存关联到`sp_equipment_group_item`
4. **移除设备**：解绑操作直接删除关联记录

**核心代码**（SpEquipmentGroupController — 完整CRUD + 主从联动）：

```java
@Controller
@RequestMapping("/basedata/equipment-group")
public class SpEquipmentGroupController extends BaseController {

    @Autowired
    private ISpEquipmentGroupService spEquipmentGroupService;
    @Autowired
    private ISpEquipmentGroupItemService spEquipmentGroupItemService;
    @Autowired
    private ISpEquipmentService spEquipmentService;

    // ============ 编组CRUD ============

    @GetMapping("/list-ui")
    public String listUI() { return "basedata/equipmentGroup/list"; }

    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req, String groupCode, String groupName) {
        QueryWrapper<SpEquipmentGroup> qw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(groupCode)) qw.like("group_code", groupCode);
        if (StringUtils.isNotEmpty(groupName)) qw.like("group_name", groupName);
        qw.orderByAsc("group_code");
        return Result.success(spEquipmentGroupService.page(req, qw));
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpEquipmentGroup record) {
        spEquipmentGroupService.saveOrUpdate(record);
        return Result.success(record.getId());
    }

    @PostMapping("/delete")
    @ResponseBody
    public Result delete(String id) {
        spEquipmentGroupService.removeById(id);
        return Result.success();
    }

    // ============ 编组内设备管理（主从联动） ============

    @PostMapping("/group-item/page")
    @ResponseBody
    public Result groupItemPage(BasePageReq req, String groupId) {
        QueryWrapper<SpEquipmentGroupItem> qw = new QueryWrapper<>();
        qw.eq("group_id", groupId);
        return Result.success(spEquipmentGroupItemService.page(req, qw));
    }

    @PostMapping("/group-item/add")
    @ResponseBody
    public Result addGroupItem(SpEquipmentGroupItem record) {
        spEquipmentGroupItemService.save(record);
        return Result.success();
    }

    @PostMapping("/group-item/delete")
    @ResponseBody
    public Result deleteGroupItem(String id) {
        spEquipmentGroupItemService.removeById(id);
        return Result.success();
    }

    /** 查询可加入编组的设备（排除已加入的，防重复） */
    @GetMapping("/available-equipment")
    @ResponseBody
    public Result availableEquipment(String groupId) {
        // 查询编组已有设备
        QueryWrapper<SpEquipmentGroupItem> qw = new QueryWrapper<>();
        qw.eq("group_id", groupId);
        List<SpEquipmentGroupItem> existing = spEquipmentGroupItemService.list(qw);
        Set<String> existingCodes = new HashSet<>();
        for (SpEquipmentGroupItem item : existing) {
            if (item.getEquipmentCode() != null) existingCodes.add(item.getEquipmentCode());
        }
        // 返回未被加入此编组的设备
        List<SpEquipment> allEquip = spEquipmentService.list();
        List<Map<String, String>> result = new ArrayList<>();
        for (SpEquipment e : allEquip) {
            if (!existingCodes.contains(e.getEquipmentCode())) {
                Map<String, String> m = new HashMap<>();
                m.put("id", e.getId());
                m.put("equipmentCode", e.getEquipmentCode());
                m.put("equipmentName", e.getEquipmentName());
                result.add(m);
            }
        }
        return Result.success(result);
    }
}
```

**前端核心**（主从表联动 + Toggle）：

```javascript
// 选编组→加载其设备
table.on('row(js-group-table-filter)', function(obj) {
    var d = obj.data;
    var cur = table.checkStatus('js-group-table').data;
    // Toggle: 已选中行再次点击 → 取消选中
    if (cur.length > 0 && cur[0].id === d.id) {
        obj.tr.find('.layui-table-radio i').trigger('click');
        equipTable.reload({ url: '', data: [] });
        return;
    }
    // 选中新行 → 加载关联设备
    equipTable.reload({
        url: '/basedata/equipment-group/group-item/page',
        where: { groupId: d.id }
    });
});
```

---

### 4.4 加工单元定义

**功能概述**：定义生产加工单元并绑定班组，一个加工单元可绑定多个班组。

**数据库表**：`sp_process_unit`、`sp_process_unit_team`

**实现文件**：
- 控制器：`SpProcessUnitController.java`（`/basedata/process-unit`）
- 页面：`basedata/processUnit/list.ftl`、`addOrUpdate.ftl`、`unitTeam.ftl`

**核心设计思路**：
1. **加工单元属性**：单元代码、名称、类型、标准产能、是否含线边库
2. **班组绑定**：上方加工单元表（单选行）→ 下方班组表联动加载
3. **班组选择弹窗**：弹出班组列表表格，单选后点击"确定绑定"完成关联
4. **解绑操作**：直接删除关联记录

**核心代码**（SpProcessUnitController — 加工单元CRUD + 班组绑定）：

```java
@Controller
@RequestMapping("/basedata/process-unit")
public class SpProcessUnitController extends BaseController {

    @Autowired
    private ISpProcessUnitService spProcessUnitService;
    @Autowired
    private ISpProcessUnitTeamService spProcessUnitTeamService;

    // ============ 加工单元CRUD ============

    @GetMapping("/list-ui")
    public String listUI() { return "basedata/processUnit/list"; }

    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req, String unitCode, String unitName) {
        QueryWrapper<SpProcessUnit> qw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(unitCode)) qw.like("unit_code", unitCode);
        if (StringUtils.isNotEmpty(unitName)) qw.like("unit_name", unitName);
        qw.orderByAsc("unit_code");
        return Result.success(spProcessUnitService.page(req, qw));
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, @RequestParam(required = false) String id) {
        if (StringUtils.isNotEmpty(id)) {
            model.addAttribute("result", spProcessUnitService.getById(id));
        }
        return "basedata/processUnit/addOrUpdate";
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpProcessUnit record) {
        spProcessUnitService.saveOrUpdate(record);
        return Result.success(record.getId());
    }

    @PostMapping("/delete")
    @ResponseBody
    public Result delete(String id) {
        spProcessUnitService.removeById(id);
        return Result.success();
    }

    // ============ 班组绑定管理 ============

    @PostMapping("/unit-team/page")
    @ResponseBody
    public Result unitTeamPage(BasePageReq req, String unitId) {
        QueryWrapper<SpProcessUnitTeam> qw = new QueryWrapper<>();
        qw.eq("unit_id", unitId);
        return Result.success(spProcessUnitTeamService.page(req, qw));
    }

    @PostMapping("/unit-team/add")
    @ResponseBody
    public Result addUnitTeam(SpProcessUnitTeam record) {
        spProcessUnitTeamService.save(record);
        return Result.success();
    }

    @PostMapping("/unit-team/delete")
    @ResponseBody
    public Result deleteUnitTeam(String id) {
        spProcessUnitTeamService.removeById(id);
        return Result.success();
    }
}
```

**前端核心**（班组选择弹窗绑定）：

```javascript
// 打开班组选择弹窗
$.get('/basedata/team/list-all', function(res) {
    var rows = '';
    for (var i = 0; i < res.data.length; i++) {
        var t = res.data[i];
        rows += '<tr><td><input type="radio" name="teamRadio" value="'+t.id
             + '" data-code="'+t.teamCode+'" data-name="'+t.teamName+'"></td>'
             + '<td>'+t.teamCode+'</td><td>'+t.teamName+'</td></tr>';
    }
    layer.open({
        type: 1, title: '选择班组', area: ['500px', '420px'],
        content: '<table class="layui-table">'+rows+'</table>',
        btn: ['确定绑定', '取消'],
        yes: function(i, l) {
            var sel = l.find('input[name=teamRadio]:checked');
            if (sel.length === 0) { layer.msg('请选择一个班组'); return; }
            $.post('/basedata/process-unit/unit-team/add', {
                unitId: uid,
                teamCode: sel.attr('data-code'),
                teamName: sel.attr('data-name')
            }, function(r) {
                if (r.code === 0) { teamTable.reload(); layer.msg('绑定成功'); }
            });
            layer.close(i);
        }
    });
});
```

---

### 4.5 物料信息定义

**功能概述**：维护生产所需物料的主数据，包括编码、描述、类型、工艺流程关联。

**数据库表**：`sp_materile`

**实现文件**：
- 控制器：`SpMaterileController.java`（`/basedata/materile`）
- 列表页：`basedata/materile/list.ftl`
- 编辑页：`basedata/materile/addOrUpdate.ftl`

**核心设计思路**：
1. **物料类型下拉**：从系统字典表（`sp_sys_dict`，type='matType'）动态加载，无数据时回退到默认值（成品/半成品/原材料/辅料/包材）
2. **工艺流程关联**：下拉选择工艺流程后，自动显示流程时序过程（如 A→B→C）
3. **流程描述回填**：保存时根据flowId自动查询flowDesc写入物料记录
4. **扩展字段**：支持规格型号、尺寸、材质、来源、安全库存、提前期、图片URL等

**核心代码**（前端动态加载下拉框）：
```javascript
// 加载物料类型
$.get('/basedata/dict/list/matType', function(res) {
    var options = '<option value="">请选择</option>';
    $.each(res.data, function(i, item) {
        options += '<option value="'+item.value+'">'+(item.descr||item.name)+'</option>';
    });
    $('#js-matType').html(options);
    form.render('select');
});
// 加载工艺流程
$.get('/basedata/flow/list', function(res) {
    var options = '<option value="">请选择</option>';
    $.each(res.data, function(i, item) {
        options += '<option value="'+item.id+'">'+item.flowDesc+'</option>';
    });
    $('#js-flowId').html(options);
    form.render('select');
});
```

---

### 4.6 库房库位定义

**功能概述**：定义库房基本属性（组/排/层/列）及库位编码，扩展对接3D数字仿真仓库。

**数据库表**：`sp_warehouse`、`sp_warehouse_location`

**实现文件**：
- 控制器：`SpWarehouseController.java`（`/basedata/warehouse`）
- 页面：`basedata/warehouse/list.ftl`、`addOrUpdate.ftl`、`locationList.ftl`
- 3D仿真：`DigitalSimulationController.java`（`/digital/simulation`）→ `digitization/3DProject.ftl`

**核心设计思路**：
1. **主从表联动**：上方库房表 → 下方库位表（按warehouseId过滤）
2. **库房属性**：库房编码、名称、类型、组/排/层/列数量
3. **库位自动生成**：保存库房时根据组×排×层×列自动生成全部库位编码（格式: `CK001-01-01-01-01`）
4. **库位编辑**：弹出表单弹窗，状态下拉框（正常/占用/锁定）+ 备注编辑
5. **3D仓库集成**：工具栏"3D仓库"按钮 → 新窗口打开Three.js 3D场景，传递选中库房ID，3D场景从API动态加载货架配置（组数→货架数，层/列→货架结构）

**核心代码**（SpWarehouseController — 库位自动生成 + 3D数据API）：

```java
@Controller
@RequestMapping("/basedata/warehouse")
public class SpWarehouseController extends BaseController {

    @Autowired
    private ISpWarehouseService spWarehouseService;
    @Autowired
    private ISpWarehouseLocationService spWarehouseLocationService;

    // ============ 库房CRUD ============

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpWarehouse record) {
        spWarehouseService.saveOrUpdate(record);
        generateLocations(record);  // 自动生成库位
        return Result.success(record.getId());
    }

    /** 根据库房规格(组×排×层×列)自动生成库位编码 */
    private void generateLocations(SpWarehouse wh) {
        for (int g = 1; g <= wh.getGroupCount(); g++) {
            for (int r = 1; r <= wh.getRowCount(); r++) {
                for (int l = 1; l <= wh.getLayerCount(); l++) {
                    for (int c = 1; c <= wh.getColCount(); c++) {
                        SpWarehouseLocation loc = new SpWarehouseLocation();
                        loc.setWarehouseCode(wh.getWarehouseCode());
                        loc.setWarehouseId(wh.getId());
                        loc.setLocationCode(String.format("%s-%02d-%02d-%02d-%02d",
                                wh.getWarehouseCode(), g, r, l, c));
                        loc.setStatus("正常");
                        spWarehouseLocationService.save(loc);
                    }
                }
            }
        }
    }

    // ============ 库位管理 ============

    @PostMapping("/location/page")
    @ResponseBody
    public Result locationPage(BasePageReq req, String warehouseId) {
        QueryWrapper<SpWarehouseLocation> qw = new QueryWrapper<>();
        qw.eq("warehouse_id", warehouseId).orderByAsc("location_code");
        return Result.success(spWarehouseLocationService.page(req, qw));
    }

    @PostMapping("/location/update")
    @ResponseBody
    public Result updateLocation(String id, String status, String remark) {
        SpWarehouseLocation loc = spWarehouseLocationService.getById(id);
        if (loc != null) {
            if (status != null) loc.setStatus(status);
            if (remark != null) loc.setRemark(remark);
            spWarehouseLocationService.updateById(loc);
        }
        return Result.success();
    }

    // ============ 3D数字仿真数据API ============

    /** 获取库房货架配置（供Three.js 3D场景动态加载） */
    @GetMapping("/shelf-config")
    @ResponseBody
    public Result shelfConfig(@RequestParam(required = false) String warehouseId) {
        List<SpWarehouse> warehouses;
        if (StringUtils.isNotEmpty(warehouseId)) {
            SpWarehouse wh = spWarehouseService.getById(warehouseId);
            warehouses = wh != null ? Arrays.asList(wh) : new ArrayList<>();
        } else {
            warehouses = spWarehouseService.list();
        }
        List<Map<String, Object>> shelfList = new ArrayList<>();
        for (SpWarehouse wh : warehouses) {
            int groupCount = wh.getGroupCount() != null ? wh.getGroupCount() : 1;
            int layerCount = wh.getLayerCount() != null ? wh.getLayerCount() : 3;
            int colCount   = wh.getColCount()   != null ? wh.getColCount()   : 2;
            double spacing = 120;  // 货架组间距
            double startX  = -((groupCount - 1) * spacing) / 2.0;
            for (int g = 0; g < groupCount; g++) {
                Map<String, Object> shelf = new HashMap<>();
                shelf.put("shelfName", wh.getWarehouseName() + "-组" + (g + 1));
                shelf.put("x", startX + g * spacing);
                shelf.put("y", 27);
                shelf.put("z", 0);
                shelf.put("layerNum", layerCount);
                shelf.put("colNum", colCount);
                shelfList.add(shelf);
            }
        }
        Map<String, Object> config = new HashMap<>();
        config.put("shelfList", shelfList);
        return Result.success(config);
    }

    /** 获取库位/货物数据（供3D场景展示实时库存状态） */
    @GetMapping("/cargo-data")
    @ResponseBody
    public Result cargoData(@RequestParam(required = false) String warehouseId) {
        List<SpWarehouseLocation> locations;
        if (StringUtils.isNotEmpty(warehouseId)) {
            QueryWrapper<SpWarehouseLocation> qw = new QueryWrapper<>();
            qw.eq("warehouse_id", warehouseId).orderByAsc("location_code");
            locations = spWarehouseLocationService.list(qw);
        } else {
            locations = spWarehouseLocationService.list();
        }
        List<Map<String, Object>> cargoList = new ArrayList<>();
        for (SpWarehouseLocation loc : locations) {
            Map<String, Object> cargo = new HashMap<>();
            cargo.put("locationCode", loc.getLocationCode());
            cargo.put("status", loc.getStatus());
            cargo.put("remark", loc.getRemark());
            cargoList.add(cargo);
        }
        return Result.success(cargoList);
    }
}
```

**创新点**：将传统MES库房管理与数字孪生技术结合，库房管理人员可以直观查看仓库三维布局。

---

### 4.7 零部件定义

**功能概述**：定义产品BOM中的零部件（组件）信息，为BOM搭建提供基础数据。

**数据库表**：`sp_component`

**实现文件**：
- 控制器：`SpComponentController.java`（`/technology/component`）
- 页面：`technology/component/list.ftl`、`addOrUpdate.ftl`

**核心设计思路**：
1. **零部件属性**：零部件编码（componentCode）、名称（componentName）、描述
2. **搜索过滤**：支持按零部件名称模糊搜索
3. **CRUD操作**：新增/编辑使用spLayer弹窗表单，删除通过AJAX POST调用后端接口
4. **排序**：按零部件编码升序排列

**核心代码**（SpComponentController — 完整CRUD）：

```java
@Controller
@RequestMapping("/technology/component")
public class SpComponentController extends BaseController {

    @Autowired
    private ISpComponentService spComponentService;

    @GetMapping("/list-ui")
    public String listUI() { return "technology/component/list"; }

    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req, String componentName) {
        QueryWrapper<SpComponent> qw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(componentName)) {
            qw.like("component_name", componentName);
        }
        qw.orderByAsc("component_code");
        return Result.success(spComponentService.page(req, qw));
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, @RequestParam(required = false) String id) {
        if (StringUtils.isNotEmpty(id)) {
            model.addAttribute("result", spComponentService.getById(id));
        }
        return "technology/component/addOrUpdate";
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpComponent record) {
        spComponentService.saveOrUpdate(record);
        return Result.success(record.getId());
    }

    @PostMapping("/delete")
    @ResponseBody
    public Result delete(String id) {
        spComponentService.removeById(id);
        return Result.success();
    }
}
```

**前端核心**（spLayer表单提交 + spChildFrameResult 集成）：

```javascript
layui.use(['form', 'layer'], function() {
    var form = layui.form, layer = layui.layer;
    form.on('submit(js-submit-filter)', function(data) {
        $.ajax({
            url: '/technology/component/add-or-update',
            type: 'POST',
            data: data.field,
            success: function(res) {
                window.spChildFrameResult = res;  // spLayer 检测此值关闭弹窗
                if (res.code === 0) {
                    parent.layer.msg('保存成功', { icon: 1 });
                    parent.layui.table.reload('js-record-table');
                    var i = parent.layer.getFrameIndex(window.name);
                    if (i) parent.layer.close(i);
                } else {
                    layer.msg(res.msg || '保存失败', { icon: 2 });
                }
            },
            error: function() { layer.msg('网络错误', { icon: 2 }); }
        });
        return false;
    });
});
```

---

### 4.8 产品BOM管理

**功能概述**：管理产品BOM（物料清单）的创建、编辑和物料关联。

**数据库表**：`sp_bom`、`sp_bom_node`、`sp_bom_item`

**实现文件**：
- 控制器：`SpBomController.java`（`/technology/bom`）
- 列表页：`technology/bom/list.ftl`
- 编辑页：`technology/bom/addOrUpdate.ftl`
- 树形管理：`technology/bom/bomTree.ftl`（`SpBomNodeController`）

**核心设计思路**：
1. **BOM头表**：BOM编码、物料编码（关联物料主数据）、物料描述、版本号、工厂、状态
2. **物料搜索弹窗**：点击搜索按钮 → 弹出物料搜索面板（带搜索条件的表格）→ 选中物料后自动回填物料编码和名称
3. **spCallback机制**：spLayer弹出层扩展支持回调函数，子页面确认后将选中数据传回父页面
4. **版本号管理**：上下箭头按钮增减版本号（最小值为1）
5. **最新优先**：列表按创建时间倒序排列（`ORDER BY create_time DESC`）

**核心代码**（spLayer.spCallback扩展）：
```javascript
// spLayer.js — 支持搜索弹窗回调
yes: function(index, layero) {
    var win = layero.find('iframe')[0].contentWindow;
    if (win.doSave && typeof win.doSave === 'function') {
        win.doSave();
        var r = win.spChildFrameResult;
        if (r && r.code === 0) {
            // 调用spCallback回调，将选中数据传回父页面
            if (param.spCallback && typeof param.spCallback === 'function') {
                param.spCallback(r);
            }
            layer.close(index);
        }
    }
}
```

**树形BOM节点管理**（bomTree.ftl）：
- 使用treeTable组件展示BOM的树形层级结构
- 支持添加根节点、添加子节点、编辑节点、删除节点
- 节点属性：物料编码、用量、工序关联等

---

### 4.9 工序信息定义

**功能概述**：定义生产工艺中的工序信息，包括编号、名称、工时、制造周期、加工单元等。

**数据库表**：`sp_oper`

**实现文件**：
- 控制器：`SpOperController.java`（`/basedata/sp-oper`）
- 列表页：`technology/oper/list.ftl`
- 编辑页：`technology/oper/addOrUpdate.ftl`

**核心设计思路**：
1. **工序属性**：工序编号、工序名称、加工单元、加工单元类型、工时（h）、制造周期（h）、是否生成生产计划、备注
2. **多条件搜索**：支持按工序编号、工序名称模糊搜索
3. **表单验证**：工序编号和名称为必填项（`lay-verify="required"`）
4. **spLayer表单提交**：编辑页使用`form.on('submit')`监听提交 → AJAX POST → 设置`spChildFrameResult` → spLayer自动检测结果并关闭弹窗

**核心代码**（SpOperController — 完整CRUD + 搜索）：

```java
@Controller
@RequestMapping("/basedata/sp-oper")
public class SpOperController extends BaseController {

    @Autowired
    private ISpOperService spOperService;

    @GetMapping("/list-ui")
    public String listUI() { return "technology/oper/list"; }

    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req, String operLike, String operDescLike) {
        QueryWrapper<SpOper> qw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(operLike)) {
            qw.like("oper", operLike);
        }
        if (StringUtils.isNotEmpty(operDescLike)) {
            qw.like("oper_desc", operDescLike);
        }
        qw.orderByAsc("oper");
        return Result.success(spOperService.page(req, qw));
    }

    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SpOper record) {
        if (StringUtils.isNotEmpty(record.getId())) {
            model.addAttribute("result", spOperService.getById(record.getId()));
        }
        return "technology/oper/addOrUpdate";
    }

    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(SpOper record) {
        spOperService.saveOrUpdate(record);
        return Result.success(record.getId());
    }

    @PostMapping("/delete")
    @ResponseBody
    public Result delete(String id) {
        spOperService.removeById(id);
        return Result.success();
    }
}
```

---

### 4.10 工艺流程管理

**功能概述**：定义工艺流程（工艺路线）并关联工序，形成完整的生产工艺路线。

**数据库表**：`sp_flow`、`sp_flow_oper_relation`

**实现文件**：
- 控制器：`SpFlowOperRelationController.java`（`/basedata/flow/process`）
- 列表页：`technology/flowprocess/list.ftl`
- 编辑页：`technology/flowprocess/addOrUpdate.ftl`

**核心设计思路**：
1. **流程定义**：流程编码（flow）、流程描述（flowDesc）
2. **工序关联**：使用Layui Transfer（穿梭框）组件，左侧"全部工序"→右侧"当前Flow下工序"，可视化管理流程-工序关系
3. **流程时序**：系统根据关联的工序顺序自动生成流程时序字符串（如 A→B→C→D）
4. **数据保存**：JSON格式提交（`@RequestBody`），保存流程基础信息的同时，保存工序关联关系（先删后插）

**核心代码**（SpFlowOperRelationController — 穿梭框数据加载 + JSON保存）：

```java
@Controller
@RequestMapping("/basedata/flow/process")
public class SpFlowOperRelationController extends BaseController {

    @Autowired
    public ISpFlowService iSpFlowService;
    @Autowired
    public ISpOperService iSpOperService;
    @Autowired
    public ISpFlowOperRelationService iSpFlowOperRelationService;

    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "technology/flowprocess/list";
    }

    /** 编辑页：加载全部工序(左侧) + 当前流程已关联工序(右侧) */
    @GetMapping("/add-or-update-ui")
    public String addOrUpdateUI(Model model, SpFlow record) throws Exception {
        // 全部工序 → 穿梭框左侧
        List<SpOperVo> allSpOperVos = iSpFlowOperRelationService.allOperViewServer();
        model.addAttribute("allOper", allSpOperVos);
        if (StringUtils.isNotEmpty(record.getId())) {
            // 当前流程信息
            SpFlow flowbyId = iSpFlowService.getById(record.getId());
            model.addAttribute("flow", flowbyId);
            // 已关联工序 → 穿梭框右侧
            List<SpOperVo> currentSpOperVos =
                iSpFlowOperRelationService.currentOperViewServer(record.getId());
            model.addAttribute("currentOper", currentSpOperVos);
        }
        return "technology/flowprocess/addOrUpdate";
    }

    /** JSON格式保存流程与工序关联（先删后插） */
    @PostMapping("/add-or-update")
    @ResponseBody
    public Result addOrUpdate(@RequestBody SpFlowDto spFlowDto) throws Exception {
        return iSpFlowOperRelationService.addOrUpdate(spFlowDto);
    }

    /** 删除流程：删除头表 + 删除关联关系 */
    @PostMapping("/delete")
    @ResponseBody
    public Result deleteByTableNameId(SpFlowDto req) throws Exception {
        iSpFlowService.removeById(req.getId());
        QueryWrapper queryWrapper = new QueryWrapper();
        queryWrapper.eq("flow_id", req.getId());
        iSpFlowOperRelationService.remove(queryWrapper);
        return Result.success();
    }
}
```

**前端核心**（Transfer穿梭框 + Freemarker数据绑定）：

```javascript
layui.use(['form', 'util', 'transfer', 'util'], function () {
    var transfer = layui.transfer;
    var allOpers = [];
    var currentOpers = [];

    // Freemarker服务端渲染：全部工序
    <#list allOper as oper>
    allOpers.push({ value: '${oper.value}', title: '${oper.title}' });
    </#list>

    // 当前流程已关联工序
    <#list currentOper as oper>
    currentOpers.push('${oper.value}');
    </#list>

    // 渲染穿梭框
    transfer.render({
        elem: '#js-shuttle',
        title: ['全部工序', '当前Flow下工序'],
        data: allOpers,
        value: currentOpers,
        id: 'keyFlow'
    });

    // 提交：收集右侧数据 → JSON → 保存
    form.on('submit(js-submit-filter)', function(data) {
        data.field.spOperVoList = transfer.getData('keyFlow');
        spUtil.submitForm({
            contentType: 'application/json;charset=UTF-8',
            url: '/basedata/flow/process/add-or-update',
            data: JSON.stringify(data.field)
        });
        return false;
    });
});
```

---

### 4.11 工艺内容编制

**功能概述**：为每道工序编制详细的作业指导书（SOP），包括操作步骤、工序要求、注意事项等。

**数据库表**：`sp_oper`（工序表扩展字段）、`sp_oper_content`（工序内容表）

**实现文件**：
- 控制器：`SpOperContentController.java`（`/technology/oper-content`）
- 列表页：`technology/operContent/list.ftl`
- 编辑页：`technology/operContent/edit.ftl`

**核心设计思路**：
1. **工序列表**：展示全部工序（按工序编号排序），操作列提供"编制"按钮
2. **编制界面**：大弹窗（900×600），包含工序基本信息（编号只读）和可编辑的内容字段
3. **内容字段**：工时、制造周期、加工单元名称/类型、是否生成计划、备注
4. **实时保存**：`form.on('submit')`监听提交 → AJAX POST → 设置`spChildFrameResult` → spLayer关闭弹窗刷新列表

**核心代码**（SpOperContentController — 工序SOP编制）：

```java
@Controller
@RequestMapping("/technology/oper-content")
public class SpOperContentController extends BaseController {

    @Autowired
    private ISpOperService spOperService;

    @GetMapping("/list-ui")
    public String listUI() { return "technology/operContent/list"; }

    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req, String operLike, String operDescLike) {
        QueryWrapper<SpOper> qw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(operLike)) qw.like("oper", operLike);
        if (StringUtils.isNotEmpty(operDescLike)) qw.like("oper_desc", operDescLike);
        qw.orderByAsc("oper");
        return Result.success(spOperService.page(req, qw));
    }

    @GetMapping("/edit-ui")
    public String editUI(Model model, String id) {
        if (StringUtils.isNotEmpty(id)) {
            model.addAttribute("result", spOperService.getById(id));
        }
        return "technology/operContent/edit";
    }

    @PostMapping("/save")
    @ResponseBody
    public Result save(SpOper record) {
        spOperService.updateById(record);
        return Result.success();
    }
}
```

**前端核心**（工序编制表单，编号只读，可编辑内容字段）：

```html
<!-- 工序编号只读展示 -->
<input type="text" name="oper" value="${(result.oper)!}" readonly
       class="layui-input" style="background:#f5f5f5;">

<!-- 可编辑字段 -->
<input type="text" name="operDesc" value="${(result.operDesc)!}"
       lay-verify="required" class="layui-input">
<input type="number" step="0.1" name="operHours"
       value="${(result.operHours)!}" class="layui-input">
<input type="number" step="0.1" name="manufacturingCycle"
       value="${(result.manufacturingCycle)!}" class="layui-input">
<select name="generatePlan">
    <option value="是">是</option>
    <option value="否">否</option>
</select>
```

---

### 4.12 产品工艺查询

**功能概述**：提供产品工艺数据的综合查询功能，支持多维度搜索，只读展示。

**数据库表**：`sp_oper`

**实现文件**：
- 控制器：`SpOperQueryController.java`（`/technology/oper-query`）
- 查询页：`technology/operQuery/list.ftl`

**核心设计思路**：
1. **多维度搜索**：支持按工序编号、工序名称、加工单元三个维度联合模糊搜索
2. **只读展示**：查询页面无新增/编辑/删除按钮，仅展示序号、工序编号、工序名称、加工单元、类型、工时、制造周期、生成计划、备注
3. **重置功能**：提供重置按钮，清空所有搜索条件并恢复默认数据
4. **排序**：按工序编号升序排列

**核心代码**（SpOperQueryController — 三维度联合查询）：

```java
@Controller
@RequestMapping("/technology/oper-query")
public class SpOperQueryController extends BaseController {

    @Autowired
    private ISpOperService spOperService;

    @GetMapping("/list-ui")
    public String listUI(Model model) {
        return "technology/operQuery/list";
    }

    /** 三维度联合查询：工序编号 + 工序名称 + 加工单元 */
    @PostMapping("/page")
    @ResponseBody
    public Result page(BasePageReq req,
            String operLike, String operDescLike, String processUnitNameLike) {
        QueryWrapper<SpOper> qw = new QueryWrapper<>();
        if (StringUtils.isNotEmpty(operLike)) {
            qw.like("oper", operLike);
        }
        if (StringUtils.isNotEmpty(operDescLike)) {
            qw.like("oper_desc", operDescLike);
        }
        if (StringUtils.isNotEmpty(processUnitNameLike)) {
            qw.like("process_unit_name", processUnitNameLike);
        }
        qw.orderByAsc("oper");
        return Result.success(spOperService.page(req, qw));
    }
}
```

**前端核心**（只读查询页面，三维度搜索 + 重置）：

```html
<!-- 三维度搜索表单 -->
<form id="js-search-form" class="layui-form" lay-filter="js-q-form-filter">
    <div class="layui-form-item">
        <div class="layui-inline">
            <label class="layui-form-label">工序编号</label>
            <div class="layui-input-inline">
                <input type="text" name="operLike" class="layui-input">
            </div>
        </div>
        <div class="layui-inline">
            <label class="layui-form-label">工序名称</label>
            <div class="layui-input-inline">
                <input type="text" name="operDescLike" class="layui-input">
            </div>
        </div>
        <div class="layui-inline">
            <label class="layui-form-label">加工单元</label>
            <div class="layui-input-inline">
                <input type="text" name="processUnitNameLike" class="layui-input">
            </div>
        </div>
        <div class="layui-inline">
            <a class="layui-btn" lay-submit lay-filter="js-search-filter">
                <i class="layui-icon layui-icon-search"></i> 搜索
            </a>
            <button type="reset" class="layui-btn layui-btn-primary">
                <i class="layui-icon layui-icon-refresh"></i> 重置
            </button>
        </div>
    </div>
</form>
<!-- 只读表格：无新增/编辑/删除按钮 -->
<table class="layui-hide" id="js-record-table" lay-filter="js-record-table-filter"></table>
```

---

## 5 系统集成测试

### 5.1 前后端联调

| 测试项 | 测试方法 | 验证点 |
|--------|----------|--------|
| 角色权限分配 | 创建角色→分配菜单权限→切换用户登录 | 菜单树正确过滤显示 |
| 班组员工管理 | 创建班组→添加员工→查重保护 | 已加入员工标记"[已加入]" |
| BOM物料搜索 | 打开BOM新增页→搜索物料→选中确认 | 物料编码/名称自动回填 |
| 库房3D联动 | 库房页→点击"3D仓库"按钮 | 新窗口打开Three.js 3D场景 |
| 流程工序关联 | 新增流程→穿梭框选工序→保存 | 流程时序自动生成 |
| 下拉框数据 | 打开物料新增页 | 物料类型和工艺流程下拉框有数据 |
| Radio Toggle | 点击表格行选中→再次点击同一行 | 取消选中，联动数据清空 |

### 5.2 数据库测试

- **分页查询**：验证MyBatis-Plus分页插件正确拦截SQL，生成`SELECT COUNT(*)`和`LIMIT`子句
- **事务回滚**：角色权限保存使用`@Transactional`，任一插入失败则全部回滚
- **雪花ID**：验证`IdType.ID_WORKER_STR`生成全局唯一的字符串ID

---

## 6 系统运维规划

### 6.1 部署方案

```bash
# 编译打包
mvn clean package -DskipTests

# 运行（端口9090）
java -jar mes-1.0.0.jar

# Docker部署
docker build -t mes:latest .
docker run -d -p 9090:9090 mes:latest
```

### 6.2 监控与维护

- **日志级别**：`com.wangziyang`包设置为DEBUG，root为INFO
- **连接池监控**：Druid内置监控页面，可查看SQL执行统计、活跃连接数
- **Shiro会话**：Redis存储session，支持分布式部署后的会话共享
- **数据库备份**：建议每日定时备份MySQL mes数据库

---

## 7 创新设计说明

### 7.1 spLayer弹出层组件

在layui layer基础上封装了spLayer组件，创新点：
1. **智能表单提交**：自动检测`doSave()`函数或`#js-submit`按钮，统一处理表单提交流程
2. **spCallback回调机制**：支持搜索面板等场景的数据回调，子页面选中数据自动传回父页面
3. **轮询等待**：对于异步表单提交，以200ms间隔轮询`spChildFrameResult`（最多25次），确保获取提交结果
4. **可配置关闭/刷新**：通过`close`和`reload`参数控制弹窗关闭后的行为

### 7.2 RBAC权限控制

实现了完整的"用户-角色-菜单"三级权限控制：
1. 动态菜单树：根据当前用户角色动态构建左侧菜单
2. 祖先自动补全：保存角色权限时自动向上补全祖先菜单，避免树结构断裂
3. admin豁免：admin用户绕过角色过滤，直接查看全部菜单

### 7.3 数字孪生仓库

将传统MES的库房管理与Three.js 3D可视化技术结合：
1. 库房属性（组、排、层、列）作为3D场景的布局参数
2. 库位状态通过颜色编码在3D场景中实时展示
3. 为后续RFID/WMS系统集成预留接口

### 7.4 主从表联动交互

编组设备、加工单元、库房库位三个模块均采用"上方单选→下方联动"的主从表设计：
- Toggle选中：点击已选行取消选中，清空下方数据
- 数据隔离：下方表格的数据源完全依赖上方选中行ID
- 独立CRUD：上下表格各自的增删改操作互不影响

---

## 8 总结

本项目基于Spring Boot + MyBatis-Plus + Layui技术栈，从零搭建了一套完整的MES制造执行系统。实现了资源分配管理、BOM与组件数据管理、工艺设计管理、订单生产计划管理等七大核心模块，共计12个功能子模块。

**技术收获**：
1. 深入理解了MyBatis-Plus的QueryWrapper条件构造和分页插件原理
2. 掌握了Layui的table/form/tree/transfer等组件的综合运用
3. 实践了Freemarker模板引擎与服务端数据交互
4. 实现了Shiro的RBAC权限控制
5. 探索了Three.js在工业场景中的3D可视化应用

**后续优化方向**：
1. 引入工作流引擎（如Activiti）实现审批流程
2. 对接PLC/SCADA实现设备数据实时采集
3. 完善RFID/WMS仓储管理功能
4. 增加数据大屏的实时生产看板
5. 前端升级为Vue3 + Element Plus架构

---

> **文档版本**：v1.0  
> **编写日期**：2026年6月  
> **项目地址**：d:/javaProject/MES-Springboot/mes
