-- 1. 创建数据库并切换
CREATE DATABASE IF NOT EXISTS smart_parking
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_unicode_ci;

USE smart_parking;

-- 2. 用户表 (sys_user)
CREATE TABLE IF NOT EXISTS sys_user (
                                        id           BIGINT         PRIMARY KEY AUTO_INCREMENT COMMENT '用户ID',
                                        username     VARCHAR(50)    NOT NULL UNIQUE            COMMENT '登录用户名',
    password     VARCHAR(100)   NOT NULL                   COMMENT 'BCrypt加密密码',
    role         VARCHAR(20)    NOT NULL DEFAULT 'USER'    COMMENT '角色: ADMIN / USER',
    plate_number VARCHAR(20)    DEFAULT NULL               COMMENT '绑定车牌号',
    balance      DECIMAL(10, 2) NOT NULL DEFAULT 0.00      COMMENT '模拟账户余额(元)',
    create_time  DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time  DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 3. 车位表 (parking_space)
CREATE TABLE IF NOT EXISTS parking_space (
                                             id          BIGINT      PRIMARY KEY AUTO_INCREMENT COMMENT '车位ID',
                                             code        VARCHAR(20) NOT NULL UNIQUE            COMMENT '车位编号，如 A-01 / EV-01',
    zone        VARCHAR(30) NOT NULL                   COMMENT '所属分区，如 A区 / 充电区',
    type        VARCHAR(20) NOT NULL DEFAULT 'NORMAL'  COMMENT '车位类型: NORMAL普通 / EV充电',
    status      TINYINT     NOT NULL DEFAULT 0         COMMENT '状态: 0空闲 1普通占用 2充电中 3维护',
    version     INT         NOT NULL DEFAULT 0         COMMENT '乐观锁版本号',
    create_time DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_zone_type_status (zone, type, status)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='车位表';

-- 4. 停车与充电记录表 (parking_record)
CREATE TABLE IF NOT EXISTS parking_record (
                                              id           BIGINT         PRIMARY KEY AUTO_INCREMENT COMMENT '记录ID',
                                              plate_number VARCHAR(20)    NOT NULL                   COMMENT '车牌号',
    space_id     BIGINT         NOT NULL                   COMMENT '关联车位ID',
    in_time      DATETIME       NOT NULL                   COMMENT '入场时间',
    out_time     DATETIME       DEFAULT NULL               COMMENT '出场时间',
    charge_kwh   DECIMAL(10, 2) NOT NULL DEFAULT 0.00      COMMENT '模拟充电电量(度)',
    parking_fee  DECIMAL(10, 2) NOT NULL DEFAULT 0.00      COMMENT '停车费(元)',
    charge_fee   DECIMAL(10, 2) NOT NULL DEFAULT 0.00      COMMENT '充电费(元)',
    overtime_fee DECIMAL(10, 2) NOT NULL DEFAULT 0.00      COMMENT '超时占位费(元)',
    total_fee    DECIMAL(10, 2) NOT NULL DEFAULT 0.00      COMMENT '总费用(元)',
    status       TINYINT        NOT NULL DEFAULT 0         COMMENT '状态: 0在场 1已付离场',
    create_time  DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time  DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_plate_status (plate_number, status),
    INDEX idx_space_status (space_id, status),
    INDEX idx_in_time (in_time)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='停车充电记录表';

-- 5. 计费规则表 (billing_rule)
CREATE TABLE IF NOT EXISTS billing_rule (
                                            id               BIGINT         PRIMARY KEY AUTO_INCREMENT COMMENT '规则ID',
                                            free_minutes     INT            NOT NULL DEFAULT 15        COMMENT '免费时长(分钟)',
                                            first_hour_price DECIMAL(10, 2) NOT NULL DEFAULT 5.00      COMMENT '首小时单价(元)',
    extra_hour_price DECIMAL(10, 2) NOT NULL DEFAULT 3.00      COMMENT '后续每小时单价(元)',
    daily_cap        DECIMAL(10, 2) NOT NULL DEFAULT 40.00     COMMENT '单日封顶金额(元)',
    kwh_price        DECIMAL(10, 2) NOT NULL DEFAULT 1.20      COMMENT '电费单价(元/度)',
    overtime_fee     DECIMAL(10, 2) NOT NULL DEFAULT 2.00      COMMENT '充满后超时占位费(元/小时)',
    update_time      DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='计费规则表';

-- 6. 系统操作日志表 (operation_log)
CREATE TABLE IF NOT EXISTS operation_log (
                                             id          BIGINT       PRIMARY KEY AUTO_INCREMENT COMMENT '日志ID',
                                             operator    VARCHAR(50)  NOT NULL                   COMMENT '操作人用户名',
    action      VARCHAR(50)  NOT NULL                   COMMENT '操作动作编码',
    detail      VARCHAR(500) DEFAULT NULL               COMMENT '操作详情描述',
    create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
    INDEX idx_create_time (create_time)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='操作日志表';

-- ==================== 初始化测试数据 ====================

-- 默认计费规则（全系统保留一条生效规则 id=1）
INSERT INTO billing_rule (id, free_minutes, first_hour_price, extra_hour_price, daily_cap, kwh_price, overtime_fee)
VALUES (1, 15, 5.00, 3.00, 40.00, 1.20, 2.00)
    ON DUPLICATE KEY UPDATE id = id;

-- 初始化 12 个演示车位（6个普通车位 + 6个充电车位，其中 A-06 设为维护状态便于前端展示）
INSERT INTO parking_space (code, zone, type, status, version) VALUES
                                                                  ('A-01',  'A区',    'NORMAL', 0, 0),
                                                                  ('A-02',  'A区',    'NORMAL', 0, 0),
                                                                  ('A-03',  'A区',    'NORMAL', 0, 0),
                                                                  ('A-04',  'A区',    'NORMAL', 0, 0),
                                                                  ('A-05',  'A区',    'NORMAL', 0, 0),
                                                                  ('A-06',  'A区',    'NORMAL', 3, 0),
                                                                  ('EV-01', '充电区', 'EV',     0, 0),
                                                                  ('EV-02', '充电区', 'EV',     0, 0),
                                                                  ('EV-03', '充电区', 'EV',     0, 0),
                                                                  ('EV-04', '充电区', 'EV',     0, 0),
                                                                  ('EV-05', '充电区', 'EV',     0, 0),
                                                                  ('EV-06', '充电区', 'EV',     0, 0)
    ON DUPLICATE KEY UPDATE code = code;

-- 初始操作日志
INSERT INTO operation_log (operator, action, detail)
VALUES ('system', 'SYSTEM_INIT', '初始化停车场车位与默认计费规则');