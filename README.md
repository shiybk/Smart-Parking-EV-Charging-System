# 智慧停车与新能源充电一体化管理系统 (Smart Parking & EV Charging System)

基于 **Spring Boot 3 + Vue 3** 开发的智慧停车与新能源充电综合管理平台（当前处于项目框架搭建阶段）。

## 技术栈

| 分类 | 技术选型 | 说明 |
| :--- | :--- | :--- |
| 后端框架 | Java 17 + Spring Boot 3 | 核心业务服务 |
| 数据持久层 | MyBatis-Plus + MySQL 8.0 | 基础 CRUD 与乐观锁支持 |
| 安全与鉴权 | Spring Security + JWT | 无状态登录认证与角色权限控制 |
| 接口文档 | Knife4j (OpenAPI 3) | 交互式接口文档 |
| 前端框架 | Vue 3 (`<script setup>`) + Vite | 前端工程化开发 |
| UI 与图表 | Element Plus + ECharts | 后台管理组件库与可视化大屏 |
| 状态与请求 | Pinia + Axios | 全局状态管理与请求封装 |

## 项目结构

```text
spring_boot大设计/
├── backend/                     # Spring Boot 3 后端工程骨架
│   ├── src/main/java/com/parking/
│   │   ├── common/              # 通用返回体、异常与常量
│   │   ├── config/              # 跨域、Security/JWT、MyBatis-Plus 配置
│   │   ├── controller/          # 接口控制器层
│   │   ├── dto/                 # 请求入参对象
│   │   ├── entity/              # 数据库实体类
│   │   ├── mapper/              # MyBatis-Plus Mapper 接口
│   │   ├── service/             # 业务逻辑接口与实现 (impl/)
│   │   ├── utils/               # JWT 工具、车牌识别模拟/OCR 工具
│   │   └── vo/                  # 视图响应对象
│   └── src/main/resources/
│       ├── application.yml      # 核心配置骨架
│       ├── mapper/              # MyBatis XML 映射目录
│       └── sql/init.sql         # 数据库初始化脚本占位
├── frontend/                    # Vue 3 + Vite 前端工程骨架
│   ├── public/                  # 静态公共资源
│   └── src/
│       ├── api/                 # Axios 接口封装
│       ├── assets/              # 样式与静态资源
│       ├── components/          # 通用业务组件
│       ├── layout/              # 后台与车主端布局
│       ├── router/              # 路由与权限守卫
│       ├── stores/              # Pinia 状态管理
│       ├── utils/               # 请求拦截与通用工具
│       └── views/               # 页面视图 (admin/, user/, auth/)
└── docs/                        # 课设文档、E-R 图、答辩 PPT 与演示录屏
```

## 核心数据库表规划（5 张表）

- `sys_user`：用户表（角色、绑定车牌号、模拟账户余额）
- `parking_space`：车位表（编号、分区、普通/充电类型、四态状态、乐观锁 `version`）
- `parking_record`：停车充电记录表（车牌、车位、入出场时间、电量与复合费用）
- `billing_rule`：计费规则表（免费时长、首小时/阶梯单价、单日封顶、电费与超时占位费）
- `operation_log`：系统操作日志表（操作人、动作、详情与时间）
