import 'package:travel_planner/database/database_helper.dart';
import 'package:uuid/uuid.dart';

/// 测试数据加载器：构造一个完整的东京7日游测试用例，覆盖全部功能
class TestDataLoader {
  static const _uuid = Uuid();

  static Future<Map<String, String>> loadTokyoTrip() async {
    final db = await DatabaseHelper.instance.database;

    // ── 清空已有数据 ──
    await db.delete('travel_documents');
    await db.delete('packing_items');
    await db.delete('budget_items');
    await db.delete('itinerary_items');
    await db.delete('trips');

    final tripId = _uuid.v4();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // ═══════════════════════════════════════════
    // 1. 行程总览
    // ═══════════════════════════════════════════
    final trip = {
      'id': tripId,
      'name': '东京7日深度游',
      'destinations': '东京|箱根|镰仓',
      'start_date': today.toIso8601String(),
      'end_date': today.add(const Duration(days: 6)).toIso8601String(),
      'timezone': 'Asia/Tokyo',
      'total_budget': 28000.0,
      'budget_currency': 'CNY',
      'created_at': now.toIso8601String(),
      'updated_at': now.toIso8601String(),
    };
    await db.insert('trips', trip);

    // ═══════════════════════════════════════════
    // 2. 日程编排 — 每天 3-5 个活动，覆盖全部类别
    // ═══════════════════════════════════════════
    final itineraryItems = <Map<String, dynamic>>[];

    void addItinerary({
      required int dayOffset,
      required int hour,
      required int minute,
      int? endHour,
      int? endMinute,
      required String title,
      required String category,
      String? location,
      String? notes,
      String? urlString,
      int? reminder,
    }) {
      final date = today.add(Duration(days: dayOffset));
      final startTime = DateTime(date.year, date.month, date.day, hour, minute);
      final endTime = endHour != null
          ? DateTime(date.year, date.month, date.day, endHour, endMinute ?? 0)
          : null;
      itineraryItems.add({
        'id': _uuid.v4(),
        'trip_id': tripId,
        'title': title,
        'category': category,
        'start_time': startTime.toIso8601String(),
        'end_time': endTime?.toIso8601String(),
        'location': location,
        'notes': notes,
        'url_string': urlString,
        'reminder_minutes': reminder,
        'sort_order': itineraryItems.length,
        'created_at': now.toIso8601String(),
      });
    }

    // Day 1 — 抵达东京，新宿初探
    addItinerary(
      dayOffset: 0,
      hour: 7,
      minute: 30,
      endHour: 12,
      endMinute: 0,
      title: '北京 → 东京成田机场',
      category: 'transportation',
      location: '成田国际机场 NRT',
      notes: '航班 CA925，预计飞行3小时。提前2小时到机场值机',
      reminder: 60,
    );
    addItinerary(
      dayOffset: 0,
      hour: 12,
      minute: 30,
      endHour: 14,
      endMinute: 30,
      title: '成田 → 新宿酒店',
      category: 'transportation',
      location: '新宿区西新宿，京王广场酒店',
      notes: '乘坐 N\'EX 成田特快直达新宿站，约80分钟',
      urlString: 'https://www.xiaohongshu.com/explore/64a8e3f1000000001c01375e',
    );
    addItinerary(
      dayOffset: 0,
      hour: 15,
      minute: 0,
      title: '新宿酒店办理入住',
      category: 'accommodation',
      location: '京王广场酒店 新宿区西新宿2-2-1',
      notes: 'Booking 确认号: BKG-20240315-7789，支付方式：到店付款',
    );
    addItinerary(
      dayOffset: 0,
      hour: 17,
      minute: 0,
      endHour: 20,
      endMinute: 0,
      title: '新宿歌舞伎町 & 思出横丁晚餐',
      category: 'dining',
      location: '新宿区歌舞伎町1丁目',
      notes: '思出横丁烤串推荐：鳥貴族、思い出横丁三平。可体验立ち飲み',
      urlString: 'https://www.xiaohongshu.com/explore/6623a1b4000000001c00a1b2',
    );

    // Day 2 — 浅草 · 晴空塔 · 秋叶原
    addItinerary(
      dayOffset: 1,
      hour: 8,
      minute: 0,
      endHour: 11,
      endMinute: 30,
      title: '浅草寺 & 雷门参拜',
      category: 'attraction',
      location: '東京都台東区浅草2-3-1',
      notes: '雷门大灯笼合影，仲见世通品尝人形烧和抹茶冰淇淋。求签100日元',
      urlString: 'https://www.xiaohongshu.com/explore/6555f7c2000000002c03a1b3',
      reminder: 30,
    );
    addItinerary(
      dayOffset: 1,
      hour: 11,
      minute: 30,
      endHour: 14,
      endMinute: 0,
      title: '东京晴空塔 天空之街展望台',
      category: 'attraction',
      location: '東京都墨田区押上1-1-2',
      notes: '天望デッキ票价2100日元。晴天可远眺富士山。楼下的ソラマチ商场也可逛',
    );
    addItinerary(
      dayOffset: 1,
      hour: 14,
      minute: 0,
      endHour: 15,
      endMinute: 0,
      title: '晴空塔楼下 SOLAMACHI 午餐',
      category: 'dining',
      location: '东京晴空街道 ソラマチ',
      notes: '推荐：六厘舎つけ麺（蘸面）或一风堂拉面',
    );
    addItinerary(
      dayOffset: 1,
      hour: 16,
      minute: 0,
      endHour: 20,
      endMinute: 0,
      title: '秋叶原电器街 & 动漫周边',
      category: 'shopping',
      location: '千代田区外神田',
      notes: 'Yodobashi Camera、Animate、らしんばん淘中古手办。注意免税需满5500日元',
      urlString: 'https://www.xiaohongshu.com/explore/64f8b2c5000000001a028c03',
    );

    // Day 3 — 涩谷 · 原宿 · 表参道
    addItinerary(
      dayOffset: 2,
      hour: 9,
      minute: 0,
      endHour: 10,
      endMinute: 30,
      title: '涩谷十字路口 & SHIBUYA SKY',
      category: 'attraction',
      location: '渋谷区渋谷2-24-12 渋谷スクランブルスクエア',
      notes: '网红机位：星巴克2楼窗口拍十字路口。SHIBUYA SKY需要提前官网预约',
      urlString: 'https://www.xiaohongshu.com/explore/65a1c3d4000000001e00b8d6',
      reminder: 30,
    );
    addItinerary(
      dayOffset: 2,
      hour: 11,
      minute: 0,
      endHour: 13,
      endMinute: 0,
      title: '原宿竹下通 & 猫街',
      category: 'shopping',
      location: '渋谷区神宮前1丁目',
      notes: '竹下通可丽饼、LINE Friends旗舰店。猫街（Cat Street）是潮牌集中区',
    );
    addItinerary(
      dayOffset: 2,
      hour: 13,
      minute: 0,
      endHour: 14,
      endMinute: 0,
      title: '原宿一兰拉面午餐',
      category: 'dining',
      location: '渋谷区神宮前6-5-6 サンポウ綜合ビルB1',
    );
    addItinerary(
      dayOffset: 2,
      hour: 15,
      minute: 0,
      endHour: 18,
      endMinute: 0,
      title: '明治神宫 & 表参道逛街',
      category: 'attraction',
      location: '渋谷区代々木神園町1-1',
      notes: '清酒樽墙是经典打卡点。表参道Hills适合window shopping',
    );

    // Day 4 — 箱根一日游
    addItinerary(
      dayOffset: 3,
      hour: 7,
      minute: 0,
      endHour: 8,
      endMinute: 30,
      title: '新宿 → 箱根汤本',
      category: 'transportation',
      location: '小田急线 新宿站',
      notes: '小田急浪漫特快（ロマンスカー）直达。持有箱根周游券（Hakone Free Pass）6100日元',
      reminder: 30,
    );
    addItinerary(
      dayOffset: 3,
      hour: 9,
      minute: 0,
      endHour: 12,
      endMinute: 0,
      title: '箱根登山电车 & 大涌谷',
      category: 'attraction',
      location: '神奈川县足柄下郡箱根町',
      notes: '大涌谷黑鸡蛋必试，据说吃一个延寿7年。硫磺味很重注意防喷嚏',
    );
    addItinerary(
      dayOffset: 3,
      hour: 12,
      minute: 0,
      endHour: 13,
      endMinute: 0,
      title: '箱根湖畔午餐',
      category: 'dining',
      location: '芦之湖 桃源台附近',
      notes: '推荐：湖畔荞麦面或箱根名物山葵饭。拍照：芦之湖+富士山背景',
    );
    addItinerary(
      dayOffset: 3,
      hour: 13,
      minute: 30,
      endHour: 15,
      endMinute: 0,
      title: '芦之湖海盗船巡游',
      category: 'attraction',
      location: '箱根町 芦之湖',
      notes: '海盗船约30分钟，天气好能拍到富士山在水上的倒影',
      urlString: 'https://www.xiaohongshu.com/explore/6567a8d0000000001e02f5a1',
    );
    addItinerary(
      dayOffset: 3,
      hour: 16,
      minute: 0,
      endHour: 18,
      endMinute: 0,
      title: '箱根温泉旅馆入住',
      category: 'accommodation',
      location: '箱根汤本温泉 天成园',
      notes: '一泊二食套餐已预订。露天风吕可看山景。晚餐会席料理18:30开始',
    );

    // Day 5 — 镰仓 · 江之岛
    addItinerary(
      dayOffset: 4,
      hour: 8,
      minute: 0,
      endHour: 10,
      endMinute: 0,
      title: '新宿 → 镰仓站',
      category: 'transportation',
      location: 'JR湘南新宿线 镰仓站',
      notes: '约1小时到达。可使用Suica或JR Pass。推荐买江之电一日券800円',
    );
    addItinerary(
      dayOffset: 4,
      hour: 10,
      minute: 0,
      endHour: 11,
      endMinute: 30,
      title: '镰仓大佛 & 长谷寺',
      category: 'attraction',
      location: '神奈川县镰仓市长谷4-2-28',
      notes: '大佛内部可进入参观（20日元）。长谷寺的紫阳花（6月）非常有名',
      urlString: 'https://www.xiaohongshu.com/explore/653f1e8a000000001e02d1b7',
    );
    addItinerary(
      dayOffset: 4,
      hour: 12,
      minute: 0,
      endHour: 13,
      endMinute: 0,
      title: '镰仓高校前站 (灌篮高手路口)',
      category: 'attraction',
      location: '神奈川县镰仓市腰越1-1',
      notes: '《SLAM DUNK》经典场景。注意：禁止站在马路中间拍照！可在侧面人行道拍',
    );
    addItinerary(
      dayOffset: 4,
      hour: 13,
      minute: 0,
      endHour: 14,
      endMinute: 0,
      title: '江之岛しらす（小银鱼）午餐',
      category: 'dining',
      location: '江之岛 弁天桥附近',
      notes: '江之岛名物：生しらす丼。4-6月是渔期最新鲜',
    );
    addItinerary(
      dayOffset: 4,
      hour: 14,
      minute: 30,
      endHour: 17,
      endMinute: 30,
      title: '江之岛展望灯台 & 岩屋洞窟',
      category: 'attraction',
      location: '藤沢市江の島2-3-28',
      notes: 'Sea Candle 展望台可360度看海。岩屋洞窟退潮时可进入',
    );

    // Day 6 — 银座 · 筑地 · 台场
    addItinerary(
      dayOffset: 5,
      hour: 8,
      minute: 0,
      endHour: 10,
      endMinute: 30,
      title: '筑地场外市场 海鲜早餐',
      category: 'dining',
      location: '中央区築地4丁目',
      notes: '必吃：大和寿司/寿司大的板前寿司。海胆饭1500日元。玉子烧200日元',
      urlString: 'https://www.xiaohongshu.com/explore/651db9c3000000001d03784f',
    );
    addItinerary(
      dayOffset: 5,
      hour: 11,
      minute: 0,
      endHour: 15,
      endMinute: 0,
      title: '银座购物',
      category: 'shopping',
      location: '中央区银座',
      notes: 'Ginza Six、三越百货、UNIQLO旗舰店12层。银座Apple Store。退税：满5000日元',
    );
    addItinerary(
      dayOffset: 5,
      hour: 15,
      minute: 0,
      endHour: 20,
      endMinute: 0,
      title: '台场 高达基地 & 彩虹桥夜景',
      category: 'attraction',
      location: '江东区青海1-1-10 ダイバーシティ東京',
      notes: '1:1 独角兽高达整点有变身表演。DiverCity 7楼高达基地。彩虹桥夜景最佳机位：台场海滨公园',
      urlString: 'https://www.xiaohongshu.com/explore/65c7d2f4000000001e030a6c',
    );

    // Day 7 — 最后扫货 & 返程
    addItinerary(
      dayOffset: 6,
      hour: 9,
      minute: 0,
      endHour: 12,
      endMinute: 0,
      title: '上野阿美横町 & 药妆店扫货',
      category: 'shopping',
      location: '台东区上野6丁目',
      notes: '松本清、大国药妆、多庆屋。二木の菓子买伴手礼。注意液体携带限制',
    );
    addItinerary(
      dayOffset: 6,
      hour: 12,
      minute: 0,
      endHour: 13,
      endMinute: 0,
      title: '上野一頭や燒肉午餐',
      category: 'dining',
      location: '台東区上野4-5-11',
    );
    addItinerary(
      dayOffset: 6,
      hour: 14,
      minute: 0,
      endHour: 15,
      endMinute: 30,
      title: '成田特快 → 成田机场',
      category: 'transportation',
      location: '成田国际机场 T1',
      notes: '提前查好航班柜台。N\'EX时刻表: https://www.jreast.co.jp/nex/timetable.html',
      reminder: 30,
    );
    addItinerary(
      dayOffset: 6,
      hour: 18,
      minute: 0,
      title: '东京 → 北京',
      category: 'transportation',
      location: '成田机场 → 北京首都机场',
      notes: '航班 CA926 18:00起飞。提前3小时到机场。免税店最后补货机会',
      reminder: 120,
    );

    // 批量插入日程
    for (final item in itineraryItems) {
      await db.insert('itinerary_items', item);
    }

    // ═══════════════════════════════════════════
    // 3. 预算管理 — 覆盖全部 6 个分类，含多币种
    // ═══════════════════════════════════════════
    final budgetItems = [
      _budItem(tripId, '往返机票（北京-东京）', 5200, 'CNY', 'transportation', today.subtract(const Duration(days: 14)), 'CA925/CA926 往返，飞猪预订', now),
      _budItem(tripId, 'N\'EX 成田特快往返', 680, 'CNY', 'transportation', today, '约4000日元×2 ≈ 520元', now),
      _budItem(tripId, '箱根周游券 Hakone Free Pass', 320, 'CNY', 'transportation', today.add(const Duration(days: 3)), '6100日元 含登山电车+海盗船+缆车', now),
      _budItem(tripId, '江之电一日券', 45, 'CNY', 'transportation', today.add(const Duration(days: 4)), '800日元', now),
      _budItem(tripId, '京王广场酒店（6晚）', 8200, 'CNY', 'accommodation', today.subtract(const Duration(days: 7)), 'Booking预订，含早', now),
      _budItem(tripId, '箱根天成园温泉旅馆（1晚）', 1800, 'CNY', 'accommodation', today.add(const Duration(days: 3)), '一泊二食 露天风吕 含早晚餐', now),
      _budItem(tripId, '筑地寿司大 早餐', 180, 'CNY', 'dining', today.add(const Duration(days: 5)), '板前寿司套餐3500日元', now),
      _budItem(tripId, '思出横丁晚餐', 260, 'CNY', 'dining', today, '焼き鳥+ビール 5000日元', now),
      _budItem(tripId, '六厘舎蘸面午餐', 85, 'CNY', 'dining', today.add(const Duration(days: 1)), null, now),
      _budItem(tripId, '箱根湖畔午餐', 130, 'CNY', 'dining', today.add(const Duration(days: 3)), '2500日元', now),
      _budItem(tripId, '浅草寺门票', 5, 'CNY', 'tickets', today.add(const Duration(days: 1)), '本堂免费，求签100日元', now),
      _budItem(tripId, '晴空塔展望台门票', 110, 'CNY', 'tickets', today.add(const Duration(days: 1)), '2100日元天望デッキ', now),
      _budItem(tripId, 'SHIBUYA SKY 门票', 120, 'CNY', 'tickets', today.add(const Duration(days: 2)), '2200日元 线上预订', now),
      _budItem(tripId, '芦之湖海盗船', 55, 'CNY', 'tickets', today.add(const Duration(days: 3)), '含在周游券内 补差价', now),
      _budItem(tripId, '江之岛展望灯台', 32, 'CNY', 'tickets', today.add(const Duration(days: 4)), '600日元', now),
      _budItem(tripId, '药妆店扫货', 2500, 'CNY', 'shopping', today.add(const Duration(days: 6)), '松本清/大国药妆：面膜/眼药水/防晒/膏药', now),
      _budItem(tripId, '秋叶原手办 & 扭蛋', 800, 'CNY', 'shopping', today.add(const Duration(days: 1)), '中古手办2-3个', now),
      _budItem(tripId, '银座 UNIQLO & 免税', 1500, 'CNY', 'shopping', today.add(const Duration(days: 5)), 'UNIQLO 12层旗舰店', now),
      _budItem(tripId, '日本签证费', 250, 'CNY', 'other', today.subtract(const Duration(days: 30)), '携程代办 单次旅游签证', now),
      _budItem(tripId, '旅行保险 安联', 180, 'CNY', 'other', today.subtract(const Duration(days: 10)), '安联境外旅行险 7天 最高赔付50万', now),
      _budItem(tripId, '随身WiFi租赁', 100, 'CNY', 'other', today, '环球漫游 7天无限流量 机场自取', now),
      _budItem(tripId, '成田机场免税店', 2000, 'CNY', 'shopping', today.add(const Duration(days: 6)), '化妆品/烟酒/零食 预算预留', now),
    ];
    for (final item in budgetItems) {
      await db.insert('budget_items', item);
    }

    // ═══════════════════════════════════════════
    // 4. 打包清单 — 部分已勾选
    // ═══════════════════════════════════════════
    final packingItems = [
      _packItem(tripId, '护照', 'documents', true, false, 0, now),
      _packItem(tripId, '日本签证页', 'documents', true, false, 1, now),
      _packItem(tripId, '身份证', 'documents', true, false, 2, now),
      _packItem(tripId, '航班行程单打印件', 'documents', false, false, 3, now),
      _packItem(tripId, '酒店确认单打印件', 'documents', false, false, 4, now),
      _packItem(tripId, '日元现金（10万円）', 'finance', true, false, 5, now),
      _packItem(tripId, 'VISA 信用卡', 'finance', true, false, 6, now),
      _packItem(tripId, '银联储蓄卡', 'finance', true, false, 7, now),
      _packItem(tripId, 'Suica 交通卡', 'finance', false, false, 8, now),
      _packItem(tripId, '换洗衣物 × 4 套', 'clothing', true, false, 9, now),
      _packItem(tripId, '薄外套', 'clothing', true, false, 10, now),
      _packItem(tripId, '内衣 × 5 套', 'clothing', false, false, 11, now),
      _packItem(tripId, '泳衣（温泉用）', 'clothing', false, false, 12, now),
      _packItem(tripId, '舒适步行鞋', 'clothing', false, false, 13, now),
      _packItem(tripId, '手机 + 充电器', 'electronics', true, false, 14, now),
      _packItem(tripId, '转换插头（美标两脚）', 'electronics', true, false, 15, now),
      _packItem(tripId, '充电宝（20000mAh）', 'electronics', false, false, 16, now),
      _packItem(tripId, '相机 + 存储卡', 'electronics', false, false, 17, now),
      _packItem(tripId, '洗漱用品', 'daily', false, false, 18, now),
      _packItem(tripId, '防晒霜 SPF50+', 'daily', false, false, 19, now),
      _packItem(tripId, '折叠伞', 'daily', false, false, 20, now),
      _packItem(tripId, '晕车药', 'medical', false, false, 21, now),
      _packItem(tripId, '创可贴', 'medical', false, false, 22, now),
      _packItem(tripId, '肠胃药（正露丸）', 'medical', false, false, 23, now),
    ];
    for (final item in packingItems) {
      await db.insert('packing_items', item);
    }

    // ═══════════════════════════════════════════
    // 5. 文档收纳 — 覆盖全部 7 种类型
    // ═══════════════════════════════════════════
    final documents = [
      _docItem(tripId, 'CA925 电子行程单', 'ticket', null, 'https://www.xiaohongshu.com/explore/6531dd1b000000001e01a85c', '2026-06-18 北京→东京成田 7:30-12:00 国航CA925 经济舱 行李额2件23kg', now),
      _docItem(tripId, 'CA926 电子行程单', 'ticket', null, null, '2026-06-24 东京成田→北京 18:00-21:00 国航CA926 提前3小时值机', now),
      _docItem(tripId, '京王广场酒店确认函', 'hotel', null, null, '新宿西口步行5分钟 Booking订单BKG-7789 6/18入住-6/24退房 6晚含早 ¥8,200 到店付款 前台24小时可寄存行李', now),
      _docItem(tripId, '箱根天成园温泉旅馆', 'hotel', null, 'https://www.xiaohongshu.com/explore/6519e4d2000000001d02871c', '箱根汤本温泉 一泊二食套餐 露天风吕付 6/21入住 会席料理18:30 含接送站', now),
      _docItem(tripId, '日本单次旅游签证', 'visa', null, null, '有效期至2026-09-17 单次停留最长15天 携程代办 ¥250 出入境章请勿遮盖', now),
      _docItem(tripId, '东京地铁72小时券 & 交通攻略', 'guide', null, 'https://www.xiaohongshu.com/explore/64e8a7b2000000001c00d435', 'Tokyo Subway Ticket 72h ¥1500 覆盖13条线路 可在Bic Camera/Laox购买 配合Suica覆盖私铁', now),
      _docItem(tripId, '小紅書东京美食合集收藏', 'guide', null, 'https://www.xiaohongshu.com/explore/65b1c8f3000000001e020f3a', '已收藏10+篇攻略：築地寿司大/六厘舎蘸面/一兰拉面/一頭や燒肉/思出横丁烤串/上野阿美横町', now),
      _docItem(tripId, '镰仓江之岛 灌篮高手巡礼攻略', 'guide', null, 'https://www.xiaohongshu.com/explore/653f1e8a000000001e02d1b7', '镰仓高校前站经典路口拍照指南+江之电一日券800円+镰仓大佛+长谷寺紫阳花+江之岛展望灯台', now),
      _docItem(tripId, '安联旅行保险电子保单', 'insurance', null, null, '保单号AL-0883 保额50万 含医疗/行李延误/航班延误/紧急救援/个人责任 24小时全球救援+86-400-800-2020', now),
      _docItem(tripId, '护照首页扫描件备份', 'id_copy', null, null, '护照号E12345678 签发日期2024-03-15 有效期至2034-03-14 ⚠️加密存储 仅紧急使用 建议同时存一份给家人', now),
      _docItem(tripId, '身份证正反面扫描件', 'id_copy', null, null, '备用身份证明 出国期间国内可能需要 例如银行卡解锁等场景 加密保存', now),
    ];
    for (final doc in documents) {
      await db.insert('travel_documents', doc);
    }

    return {
      'tripId': tripId,
      'tripName': trip['name'] as String,
      'counts': '日程${itineraryItems.length}项 · 预算${budgetItems.length}笔 · 清单${packingItems.length}件 · 文档${documents.length}份',
    };
  }

  static Map<String, dynamic> _budItem(
    String tripId,
    String title,
    double amount,
    String currency,
    String category,
    DateTime date,
    String? notes,
    DateTime now,
  ) {
    return {
      'id': _uuid.v4(),
      'trip_id': tripId,
      'title': title,
      'amount': amount,
      'currency': currency,
      'category': category,
      'date': date.toIso8601String(),
      'notes': notes,
      'created_at': now.toIso8601String(),
    };
  }

  static Map<String, dynamic> _packItem(
    String tripId,
    String name,
    String category,
    bool isCompleted,
    bool isRecommended,
    int sortOrder,
    DateTime now,
  ) {
    return {
      'id': _uuid.v4(),
      'trip_id': tripId,
      'name': name,
      'category': category,
      'is_completed': isCompleted ? 1 : 0,
      'is_recommended': isRecommended ? 1 : 0,
      'sort_order': sortOrder,
      'created_at': now.toIso8601String(),
    };
  }

  static Map<String, dynamic> _docItem(
    String tripId,
    String title,
    String docType,
    String? filePath,
    String? urlString,
    String? notes,
    DateTime now,
  ) {
    return {
      'id': _uuid.v4(),
      'trip_id': tripId,
      'title': title,
      'doc_type': docType,
      'file_path': filePath,
      'url_string': urlString,
      'notes': notes,
      'created_at': now.toIso8601String(),
    };
  }
}
