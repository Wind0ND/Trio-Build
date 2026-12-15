# hiro 自有功能维护目录

本目录是定制功能入口与宿主适配层，官方基线为 nightscout/Trio `10c36fc0cba0f9baf441c7ab5dcafecdd1befce9`。新功能必须登记所有者、扩展入口及必要接入点。不得复制上游算法、驱动或设置页来制造“独立”。

扩展主菜单和设置搜索共同读取 `FeatureCatalog.swift`；`SettingItems.swift` 只引用该目录。设备操作和正在运行的模式仍复用原页面/状态，设置入口集中不改变实际设备身份或剂量。

| 定制功能 | 独立所有者 | 扩展入口 | 宿主必要接入 |
| --- | --- | --- | --- |
| 移宇恢复和短时保护 | MedtrumPumpManager、StateSyncer、BasalPulseAlarms | 泵状态、临时基础率 | 写出时复核本次指令，重启后保留无法确认的输注。取消配套段先持久化，系统闹钟读取失败保留原票据并关闭自动写入许可。 |
| 餐食与组合请求 | CarbsStorage、TreatmentsStateModel、HomeStateModel+QuickPickTreatments | 治疗页、首页、手表 | 同一次保存提交主记录和全部延迟记录，失败回滚。治疗页仅在确认取消后撤销对应提醒。 |
| 传感器数据质量与校准 | FetchGlucoseManager、GlucoseAlertCoordinator、CalibrationService | 设备、校准、警报 | 以实际计算输入复核数据时效和噪声，手工点不刷新趋势，Libre 校准绑定本次原始样本。 |
| 手表操作确认 | WatchBolusSteps、WatchRequestReceipt、AppleWatchManager | Watch、手机 | 整数步数生成唯一确认值，回执按请求配对，旧手机超时后限制无标识回执。切换发送目标时清除旧上传队列。 |
| 实时活动与诊断导出 | LiveActivityLifecycle、LogExport | 实时活动、日志 | 停用或撤权时独立清理同类型活动，分片过滤后再编码。 |
| 逐项覆盖专注模式 | AlarmControlsPolicy、AlarmControlsSettingsView、AlarmControlsIntegration | 扩展 → 闹钟设置 → 类别 | 穿透时段独立于启用时段，按预定响铃时间和原有昼夜分界判断。设备按稳定事件标识保存选择，未设置时沿用原等级和声音。 |
| 响铃横幅 | HiroAlertBannerAction、TrioApp、CriticalAlertAlarmScheduler | 停止并查看、实时活动 | 普通打开 App 不会停止闹钟。无目标的实时活动回调仅匹配唯一正在响铃且有效的记录。 |
| 移宇泵输注进度 | PeripheralManager、StateSyncer、MedtrumDoseProgressReporter | 治疗记录、首页 | 完整查询关联查询开始时的输注。实时进度及提前到达的完成报文保持有效。回归用例在 DeliveryRecoveryTests。 |
| 治疗页提交与泵进度 | TreatmentsStateModel、BolusStatus | 治疗记录、首页 | 以本次指令结果结束等待。计算刷新独立运行。剂量和进度仅取当前泵状态。 |
| 低血糖与紧急低血糖停止按钮的共享暂停 | HiroExtensions/LowGlucoseAlarmPolicy.swift | 血糖闹钟 / 闹钟设置 | GlucoseAlertCoordinator、TrioAlertManager、AlarmKit/音频、通知动作；高血糖沿用已有设置 |
| 隐私展示、查看锁、波形/参考线/配色 | PrivacyKit/Sources/PrivacyAppKit、PrivacyKit/Sources/PrivacyKit | 隐私保护 | 主页面、通知、实时活动和Widget读取独立偏好/渲染组件 |
| 后台保护、按已确认的预热窗口推迟数据中断提醒、音频保活 | BackgroundKeepAliveKit | 后台保护 | CGMWarmup 共用首页的设备时钟。只推迟中断通知与记录，保留后台恢复和真实采样时间。 |
| 24小时警报记录、occurrence与通知导航 | PrivacyKit/Sources/PrivacyKit/AlertJournal*、HiroExtensions/AlertJournal*、AlertHistoryNavigation.swift、NotificationResponseHandoff.swift | 警报记录 | 发出/触发/停止/撤销/确认时保留原始证据 |
| 闭环超时提醒与手动状态恢复窗口 | HiroExtensions/LoopTimeoutReminderPreferences.swift | 闭环超时提醒 | APS结果、手动状态和恢复流程 |
| 仅基础率闭环、模拟脉冲执行与配套段 | MedtrumLifecycleKit、MedtrumKit、HiroExtensions/BasalOnlyDosingMode.swift、BasalPulseAlarms.swift | 输注扩展 / 胰岛素泵 | DosingMode、APS及泵设置；沿用上游SMB决策 |
| 泵120小时切换、128小时上限、防时间回退 | MedtrumLifecycleKit/MedtrumExtendedLifePolicy.swift、MedtrumKit | 输注扩展 / 胰岛素泵 | 有效模式解析及显示；保留硬件限制 |
| 脉冲历史来源及颜色 | MedtrumLifecycleKit/MedtrumBasalPulseHistory.swift | 输注扩展；历史为结果显示 | 泵事件存储、历史视图；不推测旧数据来源 |
| 欧态接入、连接恢复、激活及历史 | OttaiKit | CGM扩展 | CGM目录及原生PluginSource/FetchGlucoseManager |
| 微泰AiDEX X直连、标准激活恢复、分钟历史/采纳标记 | AiDEXKit、Trio/Sources/APS/CGM/AiDEX | CGM扩展 | 设备目录、CGM源和真实入库后的采纳反馈 |
| 硅基各型号接入及GS1软件期限 | HiroSibionicsKit | CGM扩展 / 期限扩展 | CGM目录、已有读取/激活流程；保留MIT来源 |
| 欧态/微泰激活时寿命设置 | OttaiKit、AiDEXKit、HiroExtensions/ExtensionsSettingsView.swift | 期限扩展 | 新激活入口；不把参数回读当实际延期验收 |
| 包装码扫描与输入 | CGMSetupKit | CGM扩展中的设备添加流程 | 各驱动设置页调用独立输入组件 |
| 品牌资源、图标及中文适配 | HiroBranding、独立资源、scripts/apply_zh_hans.py | 应用图标；中文随系统 | 资源/本地化接入，不向上游分散写死个人数据 |
| 正常日志合并、诊断与可选日志单ZIP导出 | HiroLoggingKit、HiroExtensions/LogArchive.swift、LogExportSettingsView.swift、独立诊断事件存储 | 导出诊断 | LogExport沿用原收集/脱敏；所有选中内容使用同一时间窗口；错误仍保留 |
| 餐食草稿预测及碳水提示兼容修复 | 原Treatments/算法接入点，行为回归由GlucoseAlertCoordinatorTests保护 | 血糖闹钟可进入原血糖警报设置 | 修复上游流程，不另造碳水算法或增加无意义开关 |
| 餐时提醒仅到点闹钟，不提前占用灵动岛 | MealTimeReminderService的必要上游适配 | 原治疗页“提醒我用餐” | 使用固定时间AlarmKit闹钟而非倒计时器；保留原授权、隐私、取消和提醒内容 |

| 泵输注结果核实窗口（固定最多10秒） | HiroExtensions/DeliveryConfirmationWindow.swift、PumpDeliveryConfirmation.swift | 自动核实，无新增开关 | APS不确定错误、警报持久化与当前泵已完成的同步确认；不重发指令，不延后硬件故障 |
| 遥测App Attest失效凭据单次恢复 | HiroExtensions/AttestationRecovery.swift、TelemetryAttestor | 原遥测设置 | 仅TelemetryAttest命名空间；保留403拒绝及原失败退避 |

| 分钟极速升降闹钟、独立速度阈值和可选当前血糖门槛 | HiroExtensions/GlucoseRatePolicy.swift、GlucoseRateAlarms.swift、GlucoseRateSettingsSection.swift | 血糖闹钟 | FetchGlucoseManager频率过滤前的有效当前源数据；不改变持久化、闭环或给药 |
| 闹钟接管后通知/横幅去重及前台重放保护 | HiroExtensions/AlarmHandoff.swift、SystemAlarmObservation.swift；PrivacyKit的既有日志新增可选系统安排回执 | 自动呈现 | TrioAlertManager、AlarmKit及通知generation；成功回执不同于实际触发证据 |
| 首页最近已触发警报及紧凑线性图表 | HiroExtensions/RecentAlertRow.swift、CompactChartPolicy.swift、CompactChartPresentation.swift | 首页；记录入口沿用警报记录 | Home仅分配空间与传参；已停止/恢复内容保留，后台/查看锁遮挡，当前窗口超高数据自动扩容 |
| 极速警报隐私映射 | PrivacyKit/PrivacyPolicy.swift | 隐私保护 | 复用原中性文字、颜色及查看锁；不复制隐私实现 |

| 持续升糖与餐食提醒，含漏报和餐后、静默记录、独立隐私颜色 | HiroExtensions/MealRisePolicy.swift、MealRiseMonitor.swift、MealRiseSettingsView.swift | 扩展 → 闹钟设置 → 血糖趋势 | 只用实时 CGM 与有效餐食快照，默认 6.5 mmol/L，15/30/60/120 分钟升幅 1.2/1.5/1.8/2.5。单笔至少 10 g，进餐后 120 分钟内免漏报，餐后 60 分钟开启餐后分支，20 分钟复查。冷启动重新积累，低值恢复、断流、重复与迟到样本保护。手动查看进入原有餐食页，绝不写餐食或给药。 |
| 闹钟分组及各项响铃时长（可关闭，默认2分钟）、血糖响铃结束后15分钟复查、前台横幅开关 | HiroExtensions/AlarmControlsPolicy.swift、AlarmControlsSettingsView.swift、AlarmControlsIntegration.swift | 闹钟设置 | 系统闹钟和备用播放器统一通过 ringDuration 判断泵短时输注保护的持续默认。血糖条件由各来源复查，HiroAlertThrottle 在宿主接受时计时。关闭时保留新警报通知和记录，餐时走通知，数据中断按设置替换待发通知。Medtrum 临时基础率取消保护例外。 |
| 点按闹钟横幅停止本次响铃并打开对应警报记录 | HiroExtensions/AlarmControlsIntegration.swift、AlertHistoryNavigation.swift、AlertJournalView.swift | 警报记录、首页最近警报 | 入口只传本次警报ID；旧横幅不停止新警报，普通历史入口保持只读；餐时单次ID与原始日志共用 |

## 同步上游时

1. 保留以上模块及原持久化键；自有实现继续在所属目录维护。
2. 对宿主接入点逐个检查调用契约、原始数据身份与线程/occurrence语义。无法做到零接入，也不能用“挪了目录”冒充功能独立。
3. `scripts/check_extension_boundaries.py`核对扩展目录、路由及工程成员；随后运行受影响模块及实际Xcode检查。它不代替设备验证或证明上游更新绝不会冲突。
4. 不把标准激活、寿命参数反馈、自然超期继续出数混为一项验收。不擅改原血糖过滤、闭环间隔、治疗参数及设备限额。
