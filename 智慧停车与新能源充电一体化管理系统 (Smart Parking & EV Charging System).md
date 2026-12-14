# 智慧停车与新能源充电一体化管理系统 (Smart Parking & EV Charging System)

基于 **Spring Boot 3 + Vue 3** 开发的智慧停车与新能源充电综合管理平台。项目在传统停车场管理的基础上，融合了**新能源复合计费**、**可视化车位平面图**与**模拟车牌识别入场**三大核心亮点，旨在打造逻辑清晰、交互直观、易于扩展的现代化车场管理方案。

---

## 一、 项目亮点

*   **可视化车位平面图**：前端基于 CSS Grid + Vue 响应式状态渲染车场分区网格，实时区分 **空闲（绿）、普通占用（红）、充电中（黄）、维护（灰）** 四种状态，支持点击车位直接查看详情或操作入场/出场。
*   **模拟车牌识别入场**：支持上传含车牌的图片进行识别入场。后端预留免费云端 OCR 接口对接能力，同时内置**本地模拟兜底机制**（按文件名或预设车牌池解析），确保离线或演示环境稳定运行。
*   **停车 + 充电复合计费引擎**：支持阶梯停车计费（免费时长、首小时计价、后续阶梯计价、单日封顶）与新能源充电计费（按模拟电量计费 + 充满后超时占位费）的组合结算。
*   **并发防冲突控制**：车位分配采用数据库乐观锁（`version` 字段 / 条件更新），避免多辆车同时抢占同一车位。
*   **多维数据看板**：集成 ECharts，实时展示今日营收构成（停车费 vs 充电费）、当前车位利用率及近 7 日入场车次趋势。

---

## 二、 技术栈

| 分类           | 技术选型                        | 说明                                 |
| :------------- | :------------------------------ | :----------------------------------- |
| **后端框架**   | Java 17 + Spring Boot 3         | 核心业务服务                         |
| **数据持久层** | MyBatis-Plus + MySQL 8.0        | 简化基础 CRUD，支持乐观锁插件        |
| **安全与鉴权** | Spring Security / JWT           | 无状态登录认证与角色权限控制         |
| **接口文档**   | Knife4j (OpenAPI 3)             | 自动生成交互式接口文档，降低联调成本 |
| **前端框架**   | Vue 3 (`<script setup>`) + Vite | 现代化前端工程化开发                 |
| **UI 与图表**  | Element Plus + ECharts          | 后台管理组件库与数据可视化大屏       |
| **状态与请求** | Pinia + Axios                   | 全局状态管理与统一接口拦截           |

---

## 三、 核心功能模块

### 1. 管理员端 (ADMIN)
*   **实时监控大屏**：营收统计、车位利用率、近 7 日流量趋势图。
*   **可视化车位图**：分区查看普通车位与充电车位状态，点击车位弹窗操作入场/出场/维护切换。
*   **模拟车牌入场**：上传车辆图片，自动识别车牌并分配空闲车位。
*   **计费规则配置**：动态调整免费时长、阶梯单价、单日封顶、电费单价及超时占位费。
*   **记录与日志管理**：查询历史停车充电账单、查看系统操作日志、管理车辆黑白名单。

### 2. 车主端 (USER)
*   **账号与车辆绑定**：注册登录、绑定个人车牌号、查看模拟账户余额。
*   **车位状态查询**：实时查看停车场空闲普通车位与充电车位分布。
*   **我的账单与缴费**：查看当前在场停车/充电状态、费用明细，支持一键模拟缴费出场。

---

## 四、 数据库设计（5 张核心表）

| 表名             | 用途         | 核心字段                                                     |
| :--------------- | :----------- | :----------------------------------------------------------- |
| `sys_user`       | 用户表       | `id`, `username`, `password`, `role`(ADMIN/USER), `plate_number`, `balance` |
| `parking_space`  | 车位表       | `id`, `code`(如 A-01), `zone`(A区/充电区), `type`(NORMAL/EV), `status`(0空/1占/2充/3维护), `version`(乐观锁) |
| `parking_record` | 停车充电记录 | `id`, `plate_number`, `space_id`, `in_time`, `out_time`, `charge_kwh`, `parking_fee`, `charge_fee`, `total_fee`, `status`(0在场/1已付) |
| `billing_rule`   | 计费规则表   | `id`, `free_minutes`, `first_hour_price`, `extra_hour_price`, `daily_cap`, `kwh_price`, `overtime_fee` |
| `operation_log`  | 操作日志表   | `id`, `operator`, `action`, `detail`, `create_time`          |

---

## 五、 项目目录结构

```text
smart-parking-system/
├── backend/                     # Spring Boot 后端工程
│   ├── src/main/java/com/parking/
│   │   ├── config/              # 跨域、JWT、MyBatis-Plus 乐观锁配置
│   │   ├── controller/          # 接口层 (Auth, Space, Record, Billing, Stats)
│   │   ├── entity/              # 数据库实体类
│   │   ├── mapper/              # Mapper 接口
│   │   ├── service/             # 业务逻辑层 (含 BillingService 计费引擎)
│   │   └── utils/               # JWT 工具、车牌识别模拟/OCR 工具
│   └── src/main/resources/
│       ├── application.yml      # 数据库与端口配置
│       └── sql/init.sql         # 建表语句与初始化测试数据
├── frontend/                    # Vue 3 前端工程
│   ├── src/
│   │   ├── api/                 # Axios 接口封装
│   │   ├── components/          # 通用组件 (车位网格卡片、车牌上传弹窗)
│   │   ├── router/              # 路由与权限守卫
│   │   ├── stores/              # Pinia 状态管理
│   │   └── views/               # 页面 (Dashboard, FloorPlan, Records, UserCenter)
│   └── package.json
└── docs/                        # 课设文档、E-R 图、答辩 PPT 与演示录屏
```

---

## 六、 统一接口规范

### 1. 基础协议与通用约定

*   **路径前缀**：所有业务接口统一以 `/api` 开头（与前端 Vite `/api` 代理配置保持一致）。
*   **请求风格**：遵循 RESTful 规范，按资源模块划分路径，语义使用 `GET`（查询）、`POST`（新增/动作）、`PUT`（全量更新）、`PATCH`（局部状态变更）、`DELETE`（删除）。
*   **数据格式**：常规接口请求与响应均使用 `application/json;charset=UTF-8`；车牌图片上传接口使用 `multipart/form-data`。
*   **字段与格式规范**：
    *   JSON 字段统一采用 **小驼峰 (`camelCase`)** 命名（如 `plateNumber`、`spaceId`、`inTime`、`chargeKwh`、`totalFee`）。
    *   日期时间统一格式为 `yyyy-MM-dd HH:mm:ss`（时区 `Asia/Shanghai`）。
    *   金额与电量统一保留两位小数（后端使用 `BigDecimal`）。
*   **鉴权方式**：除登录、注册及 Knife4j 文档外，其余接口均须在请求头携带 `Authorization: Bearer <token>`。

### 2. 统一响应体格式 (`Result<T>`)

所有接口返回结构固定为以下 4 个字段，HTTP 状态码主干业务统一返回 `200`（未认证/无权限等网关或安全拦截可配合 `401` / `403`），前端 Axios 拦截器统一依据 `code` 字段判断业务成败：

*   `code`：业务状态码（整数）
*   `message`：提示信息（字符串，前端可直接用于消息提示）
*   `data`：业务数据载荷（对象 / 数组 / 基础类型，无数据时为 `null`）
*   `timestamp`：服务端毫秒时间戳

**成功响应示例：**

```json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "id": 1001,
    "plateNumber": "京A88888",
    "spaceCode": "EV-01"
  },
  "timestamp": 1765700000000
}
```

**失败响应示例：**

```json
{
  "code": 409,
  "message": "该车位刚刚已被占用，请重新选择",
  "data": null,
  "timestamp": 1765700000000
}
```

### 3. 统一分页格式 (`PageResult<T>`)

*   **请求参数（Query）**：`pageNum`（当前页码，默认 `1`）、`pageSize`（每页条数，默认 `10`，上限 `100`）。
*   **响应结构（置于 `Result.data` 中，对应 MyBatis-Plus `IPage<T>` 转换）**：

```json
{
  "code": 200,
  "message": "查询成功",
  "data": {
    "records": [],
    "total": 42,
    "pageNum": 1,
    "pageSize": 10
  },
  "timestamp": 1765700000000
}
```

### 4. 统一业务状态码 (`code`)

| 状态码 | 含义 | 典型场景说明 |
| :--- | :--- | :--- |
| `200` | 操作成功 | 请求正常处理并完成 |
| `400` | 参数校验失败 | 必填项缺失、车牌格式非法、`@Valid` 校验不通过 |
| `401` | 未登录或 Token 失效 | 未携带 Token、JWT 过期或签名无效 |
| `403` | 权限不足 | 普通车主 (`USER`) 访问管理员 (`ADMIN`) 接口 |
| `404` | 资源不存在 | 车位、停车记录或规则 ID 不存在 |
| `409` | 业务状态冲突 | 乐观锁车位抢占失败、车辆已在场重复入场、用户名已存在 |
| `422` | 业务规则不满足 | 账户余额不足、无可用空闲车位、车位处于维护状态 |
| `500` | 系统内部异常 | 未捕获的服务端异常或数据库异常 |

### 5. 核心模块接口清单

| 模块 | Method | Path | 说明 | 权限角色 |
| :--- | :--- | :--- | :--- | :--- |
| **认证与用户** | `POST` | `/api/auth/register` | 车主账号注册 | 公开 |
| | `POST` | `/api/auth/login` | 登录签发 JWT | 公开 |
| | `GET` | `/api/user/profile` | 获取当前用户信息与余额 | `USER` / `ADMIN` |
| | `PUT` | `/api/user/plate` | 绑定或修改个人车牌号 | `USER` |
| | `POST` | `/api/user/recharge` | 模拟账户余额充值 | `USER` |
| **车位管理** | `GET` | `/api/spaces` | 查询车位列表（支持 `zone`、`type`、`status` 筛选） | `USER` / `ADMIN` |
| | `GET` | `/api/spaces/{id}` | 查询单个车位详情及当前在场车辆 | `USER` / `ADMIN` |
| | `PATCH` | `/api/spaces/{id}/status` | 切换车位维护状态（正常空闲 / 维护中） | `ADMIN` |
| **停车与充电** | `POST` | `/api/records/entry` | 车辆入场（乐观锁分配车位） | `ADMIN` / `USER` |
| | `POST` | `/api/records/ocr-entry` | 上传图片模拟车牌识别并入场（`multipart/form-data`） | `ADMIN` |
| | `GET` | `/api/records/{id}/fee-preview` | 实时试算停车 + 充电复合费用明细 | `USER` / `ADMIN` |
| | `POST` | `/api/records/{id}/exit-pay` | 缴费结算并释放车位出场 | `USER` / `ADMIN` |
| | `GET` | `/api/records` | 分页查询账单记录（`USER` 仅查本人） | `USER` / `ADMIN` |
| **计费规则** | `GET` | `/api/billing/rule` | 获取当前生效的复合计费规则 | `USER` / `ADMIN` |
| | `PUT` | `/api/billing/rule` | 动态更新计费规则配置 | `ADMIN` |
| **看板与日志** | `GET` | `/api/stats/overview` | 今日营收构成（停车 vs 充电）与车位利用率 | `ADMIN` |
| | `GET` | `/api/stats/trend` | 近 7 日入场车次与营收趋势 | `ADMIN` |
| | `GET` | `/api/logs` | 分页查询系统操作日志 | `ADMIN` |

### 6. 前后端统一枚举约定

与第四节数据库表设计保持一致：

*   `sys_user.role`：`ADMIN`（管理员）/ `USER`（车主）
*   `parking_space.type`：`NORMAL`（普通车位）/ `EV`（新能源充电车位）
*   `parking_space.status`：`0` 空闲（绿）/ `1` 普通占用（红）/ `2` 充电中（黄）/ `3` 维护（灰）
*   `parking_record.status`：`0` 在场 / `1` 已付离场
