# CHECKLIST-IMS-SYS — 系统管理

> **关联**：[SLICES-IMS-SYS](./SLICES-IMS-SYS.md)

---

## 1. 范围

- [ ] S-IMS-S-01～05 完成
- [ ] 侧栏 7 L3 与走查 #15 一致
- [ ] SYS-008 租户套餐 L3（列表 + 分配套餐 · mock/IT）

## 2. SYS-001 用户

- [ ] 部门树 + 用户分页
- [ ] 抽屉仅改 IMS 角色等允许字段；**不可改** user id
- [ ] 1211 改主键被拒绝
- [ ] 列表 id 列 = Football `system_users.id`

## 3. SYS-002/003 角色菜单

- [ ] 角色列表 + 菜单树勾选保存
- [ ] 菜单抽屉：路由、权限码、类型、可见

## 4. SYS-004 字典

- [ ] 左类型右数据联动
- [ ] `dictType` / `dictValue` 命名规则
- [ ] 停用值不可删
- [ ] 含 `dict_platform_type`、`dict_sop_node_type` 等并入字典

## 5. SYS-005 参数

- [ ] 必含 key 可读写
- [ ] 1213 未知 key 拒绝

## 6. SYS-006/007

- [ ] 操作/登录日志分页
- [ ] 通知列表可读

## 7. 全局

- [ ] tenant 隔离（1504）在列表接口生效
- [ ] TESTCASES-IMS-SYS P0 100%
