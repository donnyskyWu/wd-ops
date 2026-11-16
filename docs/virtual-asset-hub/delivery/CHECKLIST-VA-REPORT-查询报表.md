# CHECKLIST-VA-REPORT — 虚拟资产查询报表

> **版本**：v1.0 | 2026-08-28  
> **关联**：[`SLICES-VA-REPORT-查询报表.md`](./SLICES-VA-REPORT-查询报表.md)

---

## 1. 范围与 FR

- [ ] 4 个 Slice 全部完成
- [ ] FR-VA-R-001 ~ FR-VA-R-004 全部实现
- [ ] 全部 API **只读**（无 POST/PUT/DELETE）

## 2. FR-VA-R-001 账号穿透

- [ ] account page + panorama API
- [ ] 聚合：采购/实名人/公司/通信/领用/风险/预警/直播/成本/附件
- [ ] 列表筛选 + 详情 Collapse
- [ ] IP 组数据权限
- [ ] P95 ≤ 2s（seed 规模）
- [ ] CSV 导出

## 3. FR-VA-R-002 SIM 穿透

- [ ] sim panorama API
- [ ] linkedAccounts + linkedCompanies
- [ ] 缴费预警摘要

## 4. FR-VA-R-003 执照穿透

- [ ] company panorama API
- [ ] 绑定账号/SIM/实名人 dedupe

## 5. FR-VA-R-004 实名人反向

- [ ] id_card_hash 索引
- [ ] 姓名模糊 + 身份证精确
- [ ] candidates 多匹配
- [ ] 五段聚合输出
- [ ] 分析师脱敏

## 6. 菜单与权限

- [ ] 菜单 6170–6174 seed
- [ ] oa:asset-report:* 权限

## 7. 全局

- [ ] 穿透页「编辑档案」外链 M4
- [ ] 子块失败单块降级
- [ ] 跨租户 1504

## 8. 测试

- [ ] TESTCASES-VA-REPORT P0 100%
- [ ] 与维护线联调：字段有值时报表非空
