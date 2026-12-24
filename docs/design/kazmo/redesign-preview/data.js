/* Realistic populated synthetic data (preview/test only — never production) */
const DATA = {
  branch: {
    ar: 'فرع المعادي', en: 'Maadi Branch',
    metaAr: 'مفتوح · 13 محطة', metaEn: 'Open · 13 stations',
    dateAr: 'الإثنين 21 ديسمبر · فرع المعادي', dateEn: 'Mon, 21 December · Maadi Branch',
    clock: '11:42 PM',
  },
  cashier: { ar: 'أحمد محمود', en: 'Ahmed Mahmoud', roleAr: 'كاشير · وردية مسائية', roleEn: 'Cashier · Evening shift', initAr: 'أم', initEn: 'AM' },
  owner: { ar: 'سالم الشريف', en: 'Salem El Sherif', roleAr: 'مالك الصالة', roleEn: 'Lounge Owner', initAr: 'سش', initEn: 'SS' },
  superAdmin: { ar: 'كريم نصار', en: 'Karim Nassar', roleAr: 'مدير المنصة', roleEn: 'Super Admin', initAr: 'كن', initEn: 'KN' },

  loungeNav: [
    { group: null, items: [{ id: '01-overview', ico: 'grid', ar: 'نظرة عامة', en: 'Overview' }] },
    { group: { ar: 'التشغيل', en: 'Operations' }, items: [
      { id: '02-live-ops', ico: 'pulse', ar: 'العمليات الحية', en: 'Live Operations', badge: '3', bCls: 'warn' },
      { id: '03-rooms', ico: 'door', ar: 'الغرف والمحطات', en: 'Rooms & Stations' },
      { id: 'extras', ico: 'cup', ar: 'المقصف والإضافات', en: 'Canteen & Extras' },
      { id: 'reviews', ico: 'star', ar: 'التقييمات', en: 'Reviews' },
    ]},
    { group: { ar: 'المال', en: 'Money' }, items: [
      { id: 'shifts', ico: 'clock', ar: 'الورديات', en: 'Shifts' },
      { id: 'payouts', ico: 'wallet', ar: 'المستحقات', en: 'Payouts' },
      { id: '08-reports', ico: 'chart', ar: 'التقارير المالية', en: 'Financial Reports' },
      { id: 'pricing', ico: 'tag', ar: 'قواعد التسعير', en: 'Pricing Rules' },
      { id: 'audit', ico: 'shield', ar: 'سجل التدقيق', en: 'Audit Log' },
    ]},
    { group: { ar: 'الإدارة', en: 'Admin' }, items: [
      { id: '07-staff', ico: 'users', ar: 'الموظفون والصلاحيات', en: 'Staff & Permissions' },
      { id: 'marketing', ico: 'megaphone', ar: 'التسويق والعروض', en: 'Marketing' },
      { id: 'tournaments', ico: 'trophy', ar: 'البطولات', en: 'Tournaments' },
      { id: 'lounge-profile', ico: 'store', ar: 'ملف الصالة والإعدادات', en: 'Venue Profile' },
    ]},
    { group: { ar: 'الدعم', en: 'Support' }, items: [
      { id: 'knowledge', ico: 'book', ar: 'مركز المعرفة', en: 'Knowledge Center' },
      { id: 'support', ico: 'headset', ar: 'الدعم الفني', en: 'Support' },
      { id: 'profile', ico: 'user', ar: 'ملفي الشخصي', en: 'My Profile' },
    ]},
  ],

  superNav: [
    { group: null, items: [{ id: '05-super-overview', ico: 'grid', ar: 'نظرة عامة على المنصة', en: 'Platform Overview' }] },
    { group: { ar: 'الشبكة', en: 'Network' }, items: [
      { id: 'sa-lounges', ico: 'building', ar: 'الصالات والملاك', en: 'Lounges & Owners' },
      { id: 'sa-users', ico: 'users', ar: 'المستخدمون', en: 'Users' },
      { id: 'sa-kyc', ico: 'shield', ar: 'مراجعات التوثيق KYC', en: 'KYC Reviews', badge: '7', bCls: 'warn' },
      { id: 'sa-cats', ico: 'layers', ar: 'الفئات والأنشطة', en: 'Categories' },
    ]},
    { group: { ar: 'المال والنمو', en: 'Finance & Growth' }, items: [
      { id: 'sa-payouts', ico: 'wallet', ar: 'تسويات المستحقات', en: 'Payouts' },
      { id: 'sa-marketing', ico: 'megaphone', ar: 'الحملات التسويقية', en: 'Marketing' },
      { id: 'sa-loyalty', ico: 'gift', ar: 'الولاء والدعوات', en: 'Loyalty & Referrals' },
      { id: 'sa-tourn', ico: 'trophy', ar: 'البطولات', en: 'Tournaments' },
    ]},
    { group: { ar: 'المنصة', en: 'Platform' }, items: [
      { id: 'sa-tickets', ico: 'ticket', ar: 'تذاكر الدعم', en: 'Support Tickets', badge: '4', bCls: '' },
      { id: 'sa-support', ico: 'headset', ar: 'إعدادات الدعم والدفع', en: 'Support & Payment' },
      { id: 'sa-policies', ico: 'file', ar: 'الشروط والسياسات', en: 'Policies' },
      { id: 'sa-faqs', ico: 'help', ar: 'الأسئلة الشائعة', en: 'FAQs' },
      { id: 'sa-sys', ico: 'settings', ar: 'إعدادات النظام', en: 'System Settings' },
    ]},
  ],

  attention: [
    {
      nameAr: 'Open Area 2 — PS5', nameEn: 'Open Area 2 — PS5',
      metaAr: 'فردي · 1 يد تحكم', metaEn: 'Solo · 1 controller', openArea: true,
      kind: 'console', state: 'bad',
      tagAr: 'في وقت إضافي', tagEn: 'Overtime',
      ovLblAr: 'متأخر', ovLblEn: 'Overtime', time: '00:04:32', ovSubAr: 'انتهى 11:38 م', ovSubEn: 'Ended 11:38 PM',
      custAr: 'هاني سمير', custEn: 'Hany Samir', initAr: 'هس', initEn: 'HS', phone: '01234567891', players: 1,
      due: '285.00',
    },
    {
      nameAr: 'غرفة 3 — PlayStation 5', nameEn: 'Room 3 — PlayStation 5',
      metaAr: 'جماعي · 2 يد تحكم', metaEn: 'Group · 2 controllers', openArea: false,
      kind: 'console', state: 'acc',
      tagAr: 'جلسة محددة', tagEn: 'Timed session',
      ovLblAr: 'المتبقي للجلسة', ovLblEn: 'Time left', time: '00:18:14', ovSubAr: 'ينتهي 12:00 ص', ovSubEn: 'Ends 12:00 AM',
      custAr: 'كريم السيد', custEn: 'Karim El Sayed', initAr: 'كس', initEn: 'KS', phone: '01023456789', players: 2,
      due: '330.00',
    },
    {
      nameAr: 'Open Area 1 — PC', nameEn: 'Open Area 1 — PC',
      metaAr: 'فردي · جهاز مكتبي RTX 4070', metaEn: 'Solo · Desktop RTX 4070', openArea: true,
      kind: 'pc', state: 'ok',
      tagAr: 'وقت مفتوح', tagEn: 'Open time',
      ovLblAr: 'الوقت المنقضي', ovLblEn: 'Elapsed', time: '00:42:05', ovSubAr: 'بدأت 11:00 م', ovSubEn: 'Started 11:00 PM',
      custAr: 'يوسف عمرو', custEn: 'Youssef Amr', initAr: 'يع', initEn: 'YA', phone: '01123456780', players: 1,
      due: '200.00', est: true,
    },
  ],

  inPlay: [
    { nameAr: 'غرفة VIP 1 — PS5', nameEn: 'VIP Room 1 — PS5', custAr: 'محمود فتحي', custEn: 'Mahmoud Fathy', ico: 'gamepad', tagAr: 'مدفوع جزئياً', tagEn: 'Partial', tagCls: 'warn', timer: '01:14:22', due: '180.00' },
    { nameAr: 'Open Area 4 — PC', nameEn: 'Open Area 4 — PC', custAr: 'عمر طارق', custEn: 'Omar Tarek', ico: 'pc', tagAr: 'وقت مفتوح', tagEn: 'Open time', tagCls: 'ok', timer: '00:29:10', due: '95.00' },
    { nameAr: 'غرفة 2 — PS5', nameEn: 'Room 2 — PS5', custAr: 'ندى حسن', custEn: 'Nada Hassan', ico: 'gamepad', tagAr: 'مدفوع', tagEn: 'Paid', tagCls: 'ok', timer: '00:52:40', due: '0.00' },
  ],

  freeTiles: [
    { nameAr: 'غرفة 4 — PS5', nameEn: 'Room 4 — PS5', subAr: 'غرفة قياسية · 100/س', subEn: 'Standard · 100/h', ico: 'gamepad' },
    { nameAr: 'Open Area 3 — PC', nameEn: 'Open Area 3 — PC', subAr: 'منطقة مفتوحة · 55/س', subEn: 'Open Area · 55/h', ico: 'pc' },
    { nameAr: 'طاولة بلياردو 2', nameEn: 'Billiards Table 2', subAr: 'منطقة مفتوحة · 70/س', subEn: 'Open Area · 70/h', ico: 'billiard' },
    { nameAr: 'محطة VR 1', nameEn: 'VR Station 1', subAr: 'غرفة قياسية · 140/س', subEn: 'Standard · 140/h', ico: 'vr' },
  ],

  requests: [
    { typeAr: 'نداء عامل', typeEn: 'Staff call', cls: '', time: '11:39', roomAr: 'غرفة 3 — PlayStation 5', roomEn: 'Room 3 — PlayStation 5', custAr: 'كريم السيد · 01023456789', custEn: 'Karim El Sayed · 01023456789', noteAr: 'طلب مناديل ورقية ومياه باردة', noteEn: 'Requested tissues & cold water', actAr: 'تم التنفيذ', actEn: 'Mark done' },
    { typeAr: 'تمديد جلسة', typeEn: 'Extension', cls: 'acc', time: '11:36', roomAr: 'غرفة 1 — PlayStation 5', roomEn: 'Room 1 — PlayStation 5', custAr: 'مصطفى سالم · 01114567890', custEn: 'Mostafa Salem · 01114567890', noteAr: 'تمديد +30 دقيقة — تقديري 75.00 ج.م', noteEn: 'Extend +30 min — est. 75.00 EGP', dual: true },
    { typeAr: 'طلب مقصف', typeEn: 'Canteen order', cls: '', time: '11:34', roomAr: 'Open Area 5 — بلياردو', roomEn: 'Open Area 5 — Billiards', custAr: 'نورهان مصطفى · 01276543210', custEn: 'Nourhan Mostafa · 01276543210', noteAr: 'شاي ×1 · مياه ×1 — 45.00 ج.م', noteEn: 'Tea ×1 · Water ×1 — 45.00 EGP', actAr: 'تم التجهيز', actEn: 'Mark ready' },
  ],

  transfers: [
    { amount: '240.00', roomAr: 'غرفة 4 · دينا رمزي', roomEn: 'Room 4 · Dina Ramzy', viaAr: 'إنستاباي · منذ 4 دقائق', viaEn: 'InstaPay · 4m ago' },
    { amount: '120.00', roomAr: 'Open Area 6 · عمرو خالد', roomEn: 'Open Area 6 · Amr Khaled', viaAr: 'محفظة إلكترونية · منذ 9 دقائق', viaEn: 'E-wallet · 9m ago' },
  ],

  rooms: [
    { nameAr: 'غرفة كبار الزوار VIP 1', nameEn: 'VIP Suite 1', subAr: 'شاشة 75" · صوت محيطي · حتى 6 لاعبين', subEn: '75" TV · Surround · up to 6 players', deviceAr: 'PlayStation 5', deviceEn: 'PlayStation 5', ico: 'gamepad', spaceAr: 'VIP', spaceEn: 'VIP', spaceCls: 'warn', solo: '140', group: '190', ctrl: '30', openTime: true, statusAr: 'متاحة', statusEn: 'Available', statusCls: 'ok', online: true },
    { nameAr: 'غرفة 3 — PlayStation 5', nameEn: 'Room 3 — PlayStation 5', subAr: 'شاشة 55" · 2 يد تحكم أساسية', subEn: '55" TV · 2 base controllers', deviceAr: 'PlayStation 5', deviceEn: 'PlayStation 5', ico: 'gamepad', spaceAr: 'غرفة قياسية', spaceEn: 'Standard', spaceCls: 'acc', solo: '90', group: '120', ctrl: '25', openTime: true, statusAr: 'مشغولة', statusEn: 'In use', statusCls: 'warn', online: true },
    { nameAr: 'Open Area 1 — PC', nameEn: 'Open Area 1 — PC', subAr: 'RTX 4070 · شاشة 240Hz', subEn: 'RTX 4070 · 240Hz Monitor', deviceAr: 'PC Esports', deviceEn: 'PC Esports', ico: 'pc', spaceAr: 'منطقة مفتوحة', spaceEn: 'Open Area', spaceCls: 'acc', solo: '55', group: '55', ctrl: '0', openTime: true, statusAr: 'مشغولة', statusEn: 'In use', statusCls: 'warn', online: true },
    { nameAr: 'Open Area 2 — PS5', nameEn: 'Open Area 2 — PS5', subAr: 'شاشة 50" · كراسي ألعاب', subEn: '50" TV · Gaming seats', deviceAr: 'PlayStation 5', deviceEn: 'PlayStation 5', ico: 'gamepad', spaceAr: 'منطقة مفتوحة', spaceEn: 'Open Area', spaceCls: 'acc', solo: '70', group: '100', ctrl: '20', openTime: false, statusAr: 'متاحة', statusEn: 'Available', statusCls: 'ok', online: true },
    { nameAr: 'طاولة بلياردو 2', nameEn: 'Billiards Table 2', subAr: 'طاولة بطولة 9 قدم', subEn: '9ft Tournament table', deviceAr: 'Billiards', deviceEn: 'Billiards', ico: 'billiard', spaceAr: 'منطقة مفتوحة', spaceEn: 'Open Area', spaceCls: 'acc', solo: '70', group: '70', ctrl: '0', openTime: true, statusAr: 'متاحة', statusEn: 'Available', statusCls: 'ok', online: true },
    { nameAr: 'محطة 7 — PC', nameEn: 'Station 7 — PC', subAr: 'تحديث كارت الشاشة وتنظيف', subEn: 'GPU servicing & cleaning', deviceAr: 'PC Standard', deviceEn: 'PC Standard', ico: 'pc', spaceAr: 'منطقة مفتوحة', spaceEn: 'Open Area', spaceCls: 'acc', solo: '45', group: '45', ctrl: '0', openTime: false, statusAr: 'صيانة', statusEn: 'Maintenance', statusCls: 'bad', online: false },
  ],

  staff: [
    { nameAr: 'أحمد محمود', nameEn: 'Ahmed Mahmoud', email: 'ahmed.m@kazmo-maadi.eg', initAr: 'أم', initEn: 'AM', roleAr: 'كاشير أول', roleEn: 'Senior Cashier', roleCls: 'acc', shiftAr: 'مناوبة مفتوحة · 8:12 م', shiftEn: 'On shift · 8:12 PM', shiftCls: 'ok', permsAr: ['الحجوزات', 'التحصيل', 'الورديات'], permsEn: ['Bookings', 'Checkout', 'Shifts'], active: 'Now', activeAr: 'الآن' },
    { nameAr: 'مريم عادل', nameEn: 'Mariam Adel', email: 'mariam.a@kazmo-maadi.eg', initAr: 'مع', initEn: 'MA', roleAr: 'مدير فرع', roleEn: 'Branch Manager', roleCls: 'warn', permsAr: ['كل الصلاحيات', 'التقارير', 'الخصومات'], permsEn: ['Full ops', 'Reports', 'Discounts'], shiftAr: 'مناوبة صباحية · انتهت', shiftEn: 'Morning · Ended', shiftCls: '', active: '2h ago', activeAr: 'منذ ساعتين' },
    { nameAr: 'زياد خالد', nameEn: 'Ziad Khaled', email: 'ziad.k@kazmo-maadi.eg', initAr: 'زخ', initEn: 'ZK', roleAr: 'كاشير', roleEn: 'Cashier', roleCls: 'acc', permsAr: ['الحجوزات', 'المقصف'], permsEn: ['Bookings', 'Canteen'], shiftAr: 'غير مناوب اليوم', shiftEn: 'Off today', shiftCls: '', active: 'Yesterday', activeAr: 'أمس' },
    { nameAr: 'حسن مصطفى', nameEn: 'Hassan Mostafa', email: 'hassan.m@kazmo-maadi.eg', initAr: 'حم', initEn: 'HM', roleAr: 'مشرف قاعة', roleEn: 'Floor Staff', roleCls: '', permsAr: ['الطلبات', 'الصيانة'], permsEn: ['Requests', 'Maintenance'], shiftAr: 'مناوبة مفتوحة · 4:00 م', shiftEn: 'On shift · 4:00 PM', shiftCls: 'ok', active: '5m ago', activeAr: 'منذ 5 د' },
    { nameAr: 'رنا سليمان', nameEn: 'Rana Soliman', email: 'rana.s@kazmo-maadi.eg', initAr: 'رس', initEn: 'RS', roleAr: 'محاسب', roleEn: 'Accountant', roleCls: 'ok', permsAr: ['التقارير', 'المستحقات', 'التدقيق'], permsEn: ['Reports', 'Payouts', 'Audit'], shiftAr: 'وصول عن بُعد', shiftEn: 'Remote access', shiftCls: '', active: '1d ago', activeAr: 'منذ يوم' },
  ],

  transactions: [
    { id: 'BK-261221-0094', date: '21 Dec · 11:18 PM', roomAr: 'غرفة 3 — PS5', roomEn: 'Room 3 — PS5', custAr: 'كريم السيد', custEn: 'Karim El Sayed', methodAr: 'نقدي', methodEn: 'Cash', bookAr: 'مكتمل', bookEn: 'Completed', bookCls: 'ok', payAr: 'مدفوع', payEn: 'Paid', payCls: 'ok', amount: '330.00' },
    { id: 'BK-261221-0091', date: '21 Dec · 10:42 PM', roomAr: 'Open Area 2 — PS5', roomEn: 'Open Area 2 — PS5', custAr: 'هاني سمير', custEn: 'Hany Samir', methodAr: 'معلّق', methodEn: 'Pending', bookAr: 'في وقت إضافي', bookEn: 'Overtime', bookCls: 'bad', payAr: 'غير مدفوع', payEn: 'Unpaid', payCls: 'warn', amount: '285.00' },
    { id: 'BK-261221-0088', date: '21 Dec · 09:50 PM', roomAr: 'VIP Suite 1 — PS5', roomEn: 'VIP Suite 1 — PS5', custAr: 'محمود فتحي', custEn: 'Mahmoud Fathy', methodAr: 'تحويل + نقد', methodEn: 'Mixed', bookAr: 'نشط', bookEn: 'In play', bookCls: 'acc', payAr: 'مدفوع جزئياً', payEn: 'Partial', payCls: 'warn', amount: '380.00' },
    { id: 'BK-261221-0083', date: '21 Dec · 08:15 PM', roomAr: 'Open Area 4 — PC', roomEn: 'Open Area 4 — PC', custAr: 'عمر طارق', custEn: 'Omar Tarek', methodAr: 'إنستاباي', methodEn: 'InstaPay', bookAr: 'مؤكد', bookEn: 'Confirmed', bookCls: 'acc', payAr: 'بانتظار مراجعة', payEn: 'Reviewing', payCls: 'warn', amount: '240.00' },
    { id: 'BK-261221-0076', date: '21 Dec · 06:30 PM', roomAr: 'طاولة بلياردو 2', roomEn: 'Billiards Table 2', custAr: 'نورهان مصطفى', custEn: 'Nourhan Mostafa', methodAr: 'نقدي', methodEn: 'Cash', bookAr: 'ملغى', bookEn: 'Cancelled', bookCls: 'bad', payAr: 'مسترد', payEn: 'Refunded', payCls: 'acc', amount: '140.00' },
  ],

  superLounges: [
    { nameAr: 'KAZMO المعادي', nameEn: 'KAZMO Maadi', cityAr: 'القاهرة', cityEn: 'Cairo', stations: 13, gmv: '48,920.00', comm: '4,892.00', statusAr: 'نشط', statusEn: 'Active', cls: 'ok' },
    { nameAr: 'أرينا مدينة نصر', nameEn: 'Nasr City Arena', cityAr: 'القاهرة', cityEn: 'Cairo', stations: 22, gmv: '64,310.00', comm: '6,431.00', statusAr: 'نشط', statusEn: 'Active', cls: 'ok' },
    { nameAr: 'نيكسوس الإسكندرية', nameEn: 'Nexus Alexandria', cityAr: 'الإسكندرية', cityEn: 'Alexandria', stations: 18, gmv: '31,450.00', comm: '3,145.00', statusAr: 'نشط', statusEn: 'Active', cls: 'ok' },
    { nameAr: 'لاونج 6 أكتوبر', nameEn: '6th October Lounge', cityAr: 'الجيزة', cityEn: 'Giza', stations: 10, gmv: '19,200.00', comm: '1,920.00', statusAr: 'قيد المراجعة', statusEn: 'Review', cls: 'warn' },
  ],

  kycQueue: [
    { nameAr: 'بلاي زون التجمع', nameEn: 'PlayZone New Cairo', metaAr: 'سجل تجاري + بطاقة ضريبية · منذ 3 ساعات', metaEn: 'CR & Tax ID · 3h ago', docs: '4/4', cls: 'warn' },
    { nameAr: 'سترايك جيمينج — طنطا', nameEn: 'Strike Gaming — Tanta', metaAr: 'إثبات ملكية المكان · منذ 6 ساعات', metaEn: 'Venue ownership doc · 6h ago', docs: '3/4', cls: 'acc' },
    { nameAr: 'فيكتوريا لاونج — المنصورة', nameEn: 'Victoria Lounge — Mansoura', metaAr: 'تجديد رخصة تشغيل · منذ يوم', metaEn: 'License renewal · 1d ago', docs: '4/4', cls: 'warn' },
  ],
};
