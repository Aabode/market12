import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:classified_marketplace_demo/theme/app_colors.dart';

/// Translates the English source strings used by the existing demo screens.
/// Keeping the source strings as keys lets the current screens reuse their
/// widgets without replacing the application's architecture.
class AppLocalization {
  const AppLocalization._();

  // Each entry contains: Dari, Pashto, English.
  static const Map<String, List<String>> _translations =
      <String, List<String>>{
    // Application, navigation and settings.
    'Home': ['خانه', 'کور', 'Home'],
    'Categories': ['دسته‌بندی‌ها', 'کټګورۍ', 'Categories'],
    'Category': ['دسته‌بندی', 'کټګوري', 'Category'],
    'Create Add': ['ایجاد آگهی', 'اعلان جوړ کړئ', 'Create Add'],
    'My Adds': ['آگهی‌های من', 'زما اعلانونه', 'My Adds'],
    'My adds': ['آگهی‌های من', 'زما اعلانونه', 'My Adds'],
    'All Ads': ['همه آگهی‌ها', 'ټول اعلانونه', 'All Ads'],
    'Profile': ['پروفایل', 'پروفایل', 'Profile'],
    'Setting': ['تنظیمات', 'تنظیمات', 'Settings'],
    'Settings': ['تنظیمات', 'تنظیمات', 'Settings'],
    'Language': ['زبان', 'ژبه', 'Language'],
    'Select Language': ['انتخاب زبان', 'ژبه غوره کړئ', 'Select Language'],
    'Dari': ['دری', 'دري', 'Dari'],
    'Pashto': ['پښتو', 'پښتو', 'Pashto'],
    'English': ['انګلیسي', 'انګلیسي', 'English'],
    'Arabic': ['عربی', 'عربي', 'Arabic'],
    'Hindi': ['هندی', 'هندي', 'Hindi'],
    'Russian': ['روسی', 'روسي', 'Russian'],
    'French': ['فرانسوی', 'فرانسوي', 'French'],
    'Italian': ['ایتالیایی', 'ایټالوي', 'Italian'],
    'Skip': ['رد کردن', 'تېر کړئ', 'Skip'],
    'Log Out': ['خروج', 'وتل', 'Log Out'],
    'Logout': ['خروج', 'وتل', 'Logout'],
    'Do you want to logout?': [
      'آیا می‌خواهید از حساب خارج شوید؟',
      'ایا غواړئ له حساب څخه ووځئ؟',
      'Do you want to logout?',
    ],
    'Cancel': ['لغو کردن', 'لغوه کړئ', 'Cancel'],
    'Yes': ['بله', 'هو', 'Yes'],
    'No': ['نه', 'نه', 'No'],
    'Submit': ['ارسال', 'لېږل', 'Submit'],
    'Other': ['دیگر', 'نور', 'Other'],
    'Add advertise': ['آگهی اضافه کنید', 'اعلان اضافه کړئ', 'Add advertise'],
    'Favourite': ['علاقه‌مندی‌ها', 'خوښې اعلانونه', 'Favourite'],
    'Favorites': ['علاقه‌مندی‌ها', 'خوښې اعلانونه', 'Favorites'],
    'No saved advertisements': [
      'آگهی ذخیره‌شده‌ای نیست',
      'خوندي شوي اعلانونه نشته',
      'No saved advertisements',
    ],
    'Advertisements you save will appear here.': [
      'آگهی‌هایی که ذخیره می‌کنید اینجا نمایش داده می‌شوند.',
      'هغه اعلانونه چې خوندي کوئ دلته به ښکاره شي.',
      'Advertisements you save will appear here.',
    ],
    'Remove favorite': ['حذف از علاقه‌مندی‌ها', 'له خوښو لرې کړئ', 'Remove favorite'],
    'Messages': ['پیام‌ها', 'پیغامونه', 'Messages'],
    'No conversations': ['گفتگویی نیست', 'خبرې اترې نشته', 'No conversations'],
    'Contact a seller to start a conversation.': [
      'برای شروع گفتگو با فروشنده تماس بگیرید.',
      'د خبرو پیلولو لپاره له پلورونکي سره اړیکه ونیسئ.',
      'Contact a seller to start a conversation.',
    ],
    'Advertisement': ['آگهی', 'اعلان', 'Advertisement'],
    'Retry': ['تلاش دوباره', 'بیا هڅه وکړئ', 'Retry'],
    'Write a message': ['پیام بنویسید', 'پیغام ولیکئ', 'Write a message'],
    'Block User': ['مسدود کردن کاربر', 'د کاروونکي بندول', 'Block User'],
    'Chat': ['گفتگو', 'چیټ', 'Chat'],
    'Bidding Credit': ['اعتبار مزایده', 'د مزایدې اعتبار', 'Bidding Credit'],
    'Paid Packages': ['بسته‌های پولی', 'د پیسو بسته‌ګانې', 'Paid Packages'],
    'Promoted Ads': ['آگهی‌های تبلیغ‌شده', 'ترویج شوي اعلانونه', 'Promoted Ads'],
    'Bank Account Detail': ['جزئیات حساب بانکی', 'د بانکي حساب تفصیل', 'Bank Account Detail'],
    'Support chat & help Center': [
      'گفتگوی پشتیبانی و مرکز راهنما',
      'د ملاتړ چیټ او د مرستې مرکز',
      'Support chat & help Center',
    ],
    'Change Mode': ['تغییر حالت', 'حالت بدل کړئ', 'Change Mode'],
    'About Us': ['درباره ما', 'زموږ په اړه', 'About Us'],
    'Share Afghan Bazar': ['اشتراک Afghan Bazar', 'Afghan Bazar شریک کړئ', 'Share Afghan Bazar'],
    'Rate Afghan Bazar': ['امتیاز Afghan Bazar', 'Afghan Bazar ته امتیاز ورکړئ', 'Rate Afghan Bazar'],
    'Privacy Policy': ['سیاست حریم خصوصی', 'د خصوصی ژوند پالیسي', 'Privacy Policy'],
    'Terms of Use': ['شرایط استفاده', 'د کارونې شرایط', 'Terms of Use'],

    // Onboarding and home.
    'Buy, sell, request, exchange any item easily': [
      'خرید، فروش، درخواست و تبادل هر چیزی را به‌آسانی انجام دهید',
      'په اسانه د هر څه خرید، پلور، غوښتنه او تبادله وکړئ',
      'Buy, sell, request, exchange any item easily',
    ],
    'Add post and buy as per you,r wish': [
      'آگهی بگذارید و طبق میل خود خرید کنید',
      'اعلان وکړئ او د خپل خوښې مطابق خرید وکړئ',
      'Add a post and buy as you wish',
    ],
    'Call or Chat Advertiser directly through app': [
      'مستقیماً از طریق اپلیکیشن با تبلیغ‌کننده تماس بگیرید یا چت کنید',
      'په اپ کې مستقیماً له اعلان کوونکي سره تماس ونیسئ یا چیټ کړئ',
      'Call or chat with the advertiser directly through the app',
    ],
    'Welcome home': ['به خانه خوش آمدید', 'په کور ښه راغلاست', 'Welcome home'],
    'What are you looking for?': [
      'به دنبال چه چیزی هستید؟',
      'څه لټوی؟',
      'What are you looking for?',
    ],
    'What are looking for?': [
      'به دنبال چه چیزی هستید؟',
      'څه لټوی؟',
      'What are you looking for?',
    ],
    'Show all': ['نمایش همه', 'ټول وښیه', 'Show all'],
    'All Items': ['همه موارد', 'ټول شیان', 'All Items'],
    'Featured': ['ویژه', 'خاص', 'Featured'],
    'Popular Vehicles': ['وسایط محبوب', 'مشهور موټرونه', 'Popular Vehicles'],
    'Properties': ['املاک', 'جایداد', 'Properties'],
    'Real estate': ['املاک', 'جایداد', 'Real estate'],
    'Services': ['خدمات', 'خدمات', 'Services'],
    'Commercial': ['تجاری', 'سوداګریز', 'Commercial'],
    'Commerical': ['تجاری', 'سوداګریز', 'Commercial'],
    'Limited Offer': ['پیشنهاد محدود', 'محدود وړاندیز', 'Limited Offer'],
    '10% Off': ['۱۰٪ تخفیف', '۱۰٪ تخفیف', '10% Off'],
    '20% Off': ['۲۰٪ تخفیف', '۲۰٪ تخفیف', '20% Off'],
    '50% Off': ['۵۰٪ تخفیف', '۵۰٪ تخفیف', '50% Off'],
    '70% Off': ['۷۰٪ تخفیف', '۷۰٪ تخفیف', '70% Off'],
    'Notifications': ['اعلان‌ها', 'اطلاعیه‌ها', 'Notifications'],
    'No notifications': ['بدون اعلان', 'اطلاعیه نشته', 'No notifications'],
    'You are all caught up': [
      'شما همه اعلان‌ها را دیدید',
      'تاسو ټول اعلانونه لیدلي دي',
      'You are all caught up',
    ],
    'Update Your Profile Information': [
      'اطلاعات پروفایل خود را به‌روزرسانی کنید',
      'د پروفایل معلومات تازه کړئ',
      'Update Your Profile Information',
    ],
    'Location': ['موقعیت', 'موقعیت', 'Location'],
    'Province': ['ولایت', 'ولایت', 'Province'],
    'City': ['شهر', 'ښار', 'City'],
    'Create advertisement': ['ایجاد آگهی', 'اعلان جوړ کړئ', 'Create advertisement'],
    'Title': ['عنوان', 'سرلیک', 'Title'],
    'Description': ['توضیحات', 'تشریح', 'Description'],
    'Price in AFN': ['قیمت به افغانی', 'بیه په افغانۍ', 'Price in AFN'],
    'Condition': ['وضعیت', 'حالت', 'Condition'],
    'Published': ['نشر شده', 'خپور شوی', 'Published'],
    'New': ['نو', 'نوی', 'New'],
    'Used': ['مستعمل', 'کارول شوی', 'Used'],
    'Refurbished': ['بازسازی‌شده', 'بیا رغول شوی', 'Refurbished'],
    'Not applicable': ['قابل تطبیق نیست', 'اړوند نه دی', 'Not applicable'],
    'new': ['نو', 'نوی', 'New'],
    'used': ['مستعمل', 'کارول شوی', 'Used'],
    'refurbished': ['بازسازی‌شده', 'بیا رغول شوی', 'Refurbished'],
    'Add images': ['افزودن تصاویر', 'انځورونه زیات کړئ', 'Add images'],
    'Submit for review': ['ارسال برای بررسی', 'د بیاکتنې لپاره ولېږئ', 'Submit for review'],
    'Choose category': ['انتخاب دسته‌بندی', 'کټګوري غوره کړئ', 'Choose category'],
    'Choose province': ['انتخاب ولایت', 'ولایت غوره کړئ', 'Choose province'],
    'Choose city (optional)': ['انتخاب شهر (اختیاری)', 'ښار غوره کړئ (اختیاري)', 'Choose city (optional)'],
    'The advertisement is pending moderation.': [
      'آگهی در انتظار بررسی است.',
      'اعلان د څېړنې په تمه دی.',
      'The advertisement is pending moderation.',
    ],
    'Uploading images': ['در حال بارگذاری تصاویر', 'انځورونه پورته کېږي', 'Uploading images'],
    'Filters': ['فیلترها', 'چاڼګرونه', 'Filters'],
    'Minimum price (AFN)': ['حداقل قیمت (افغانی)', 'ټیټه بیه (افغانۍ)', 'Minimum price (AFN)'],
    'Maximum price (AFN)': ['حداکثر قیمت (افغانی)', 'لوړه بیه (افغانۍ)', 'Maximum price (AFN)'],
    'All provinces': ['همه ولایت‌ها', 'ټول ولایتونه', 'All provinces'],
    'All cities': ['همه شهرها', 'ټول ښارونه', 'All cities'],
    'Any condition': ['هر وضعیت', 'هر حالت', 'Any condition'],
    'Date posted': ['تاریخ نشر', 'د خپرېدو نېټه', 'Date posted'],
    'Any time': ['هر زمان', 'هر وخت', 'Any time'],
    'Last 24 hours': ['۲۴ ساعت گذشته', 'وروستي ۲۴ ساعته', 'Last 24 hours'],
    'Last 7 days': ['۷ روز گذشته', 'وروستۍ ۷ ورځې', 'Last 7 days'],
    'Last 30 days': ['۳۰ روز گذشته', 'وروستۍ ۳۰ ورځې', 'Last 30 days'],
    'Sort by': ['مرتب‌سازی بر اساس', 'ترتیب د', 'Sort by'],
    'Price: low to high': ['قیمت: کم به زیاد', 'بیه: له ټیټې تر لوړې', 'Price: low to high'],
    'Price: high to low': ['قیمت: زیاد به کم', 'بیه: له لوړې تر ټیټې', 'Price: high to low'],
    'Apply filters': ['اعمال فیلترها', 'چاڼګرونه پلي کړئ', 'Apply filters'],
    'Sign in to publish an advertisement.': [
      'برای نشر آگهی وارد شوید.',
      'د اعلان خپرولو لپاره ننوځئ.',
      'Sign in to publish an advertisement.',
    ],
    'Enter a valid price.': [
      'قیمت معتبر وارد کنید.',
      'سمه بیه وارد کنید.',
      'Enter a valid price.',
    ],
    'Maximum must be at least minimum.': [
      'حداکثر باید حداقل یا بیشتر باشد.',
      'لوړه بیه باید له ټیټې سره برابره یا زیاته وي.',
      'Maximum must be at least minimum.',
    ],
    'You can add up to 5 images.': [
      'حداکثر پنج تصویر اضافه کنید.',
      'تر پنځو انځورونو پورې زیاتولی شئ.',
      'You can add up to 5 images.',
    ],
    'Enter a title from 3 to 120 characters.': [
      'عنوان باید بین ۳ تا ۱۲۰ نویسه باشد.',
      'سرلیک باید له ۳ څخه تر ۱۲۰ تورو وي.',
      'Enter a title from 3 to 120 characters.',
    ],
    'Description must be 10,000 characters or less.': [
      'توضیحات نباید بیش از ۱۰٬۰۰۰ نویسه باشد.',
      'تشریح باید تر ۱۰٬۰۰۰ تورو زیاته نه وي.',
      'Description must be 10,000 characters or less.',
    ],
    'Enter a non-negative price.': [
      'قیمت نمی‌تواند منفی باشد.',
      'بیه منفي کېدای نه شي.',
      'Enter a non-negative price.',
    ],
    'Some advertisement images failed to upload.': [
      'بارگذاری برخی تصاویر آگهی ناموفق بود.',
      'د اعلان د ځینو انځورونو پورته کول ناکام شول.',
      'Some advertisement images failed to upload.',
    ],
    'images failed to upload.': [
      'تصاویر بارگذاری نشد.',
      'انځورونه پورته نه شول.',
      'images failed to upload.',
    ],
    'Could not load locations.': [
      'بارگذاری موقعیت‌ها ناموفق بود.',
      'د موقعیتونو پورته کول ناکام شول.',
      'Could not load locations.',
    ],
    'Select your province and city': [
      'ولایت و شهر خود را انتخاب کنید',
      'خپله ولایت او ښار غوره کړئ',
      'Select your province and city',
    ],
    'Select province': ['ولایت را انتخاب کنید', 'ولایت غوره کړئ', 'Select province'],
    'Select city': ['شهر را انتخاب کنید', 'ښار غوره کړئ', 'Select city'],
    'Select a province first': [
      'ابتدا ولایت را انتخاب کنید',
      'لومړی ولایت غوره کړئ',
      'Select a province first',
    ],
    'No verified cities available yet': [
      'هنوز شهر تأییدشده‌ای موجود نیست',
      'لا تر اوسه تصدیق شوي ښارونه نشته',
      'No verified cities available yet',
    ],
    'Cities will be added by administrators after verification': [
      'شهرها پس از تأیید توسط مدیران اضافه خواهند شد',
      'شهرونه به د مدیرانو له خوا له تصدیق وروسته اضافه شي',
      'Cities will be added by administrators after verification',
    ],
    'Save location': ['ذخیره موقعیت', 'موقعیت خوندي کړئ', 'Save location'],
    'Select Country': ['انتخاب کشور', 'هیواد غوره کړئ', 'Select Country'],
    'Email Address': ['نشانی ایمیل', 'د ایمیل پته', 'Email Address'],
    'Password': ['رمز عبور', 'پسورد', 'Password'],
    'Show password': ['نمایش رمز عبور', 'پسورد ښکاره کړئ', 'Show password'],
    'Hide password': ['مخفی کردن رمز عبور', 'پسورد پټ کړئ', 'Hide password'],
    'This is a sample advertisement in Afghan Bazar.': [
      'این یک آگهی نمونه در Afghan Bazar است.',
      'دا د Afghan Bazar یوه نمونه اعلان دی.',
      'This is a sample advertisement in Afghan Bazar.',
    ],
    'Use Current Location': [
      'استفاده از موقعیت فعلی',
      'له فعلی موقعیت څخه کار واخلئ',
      'Use Current Location',
    ],
    'Search area, city or country': [
      'جستجوی منطقه، شهر یا کشور',
      'د سیمې، ښار یا هیواد لټون',
      'Search area, city or country',
    ],
    'Recent': ['اخیر', 'وروستی', 'Recent'],
    'Afghanistan': ['افغانستان', 'افغانستان', 'Afghanistan'],
    'Kabul, Afghanistan': ['کابل، افغانستان', 'کابل، افغانستان', 'Kabul, Afghanistan'],
    'Herat, Afghanistan': ['هرات، افغانستان', 'هرات، افغانستان', 'Herat, Afghanistan'],
    'Kandahar, Afghanistan': ['قندهار، افغانستان', 'قندهار، افغانستان', 'Kandahar, Afghanistan'],
    'Mazar-i-Sharif, Afghanistan': [
      'مزارشریف، افغانستان',
      'مزارشریف، افغانستان',
      'Mazar-i-Sharif, Afghanistan',
    ],
    'Balkh, Afghanistan': ['بلخ، افغانستان', 'بلخ، افغانستان', 'Balkh, Afghanistan'],
    'Best furniture in Afghanistan': [
      'بهترین مبلمان در افغانستان',
      'په افغانستان کې غوره فرنیچر',
      'Best furniture in Afghanistan',
    ],
    'Try this app now': ['حالا این اپلیکیشن را امتحان کنید', 'دا اپ اوس وکاروئ', 'Try this app now'],
    'Buy and sell locally in Afghanistan': [
      'در افغانستان به‌صورت محلی خرید و فروش کنید',
      'په افغانستان کې په محلي ډول خرید او پلور وکړئ',
      'Buy and sell locally in Afghanistan',
    ],

    // Marketplace categories and listing content.
    'Vehicles': ['وسایط', 'موټرونه', 'Vehicles'],
    'Electronics': ['الکترونیک', 'الکترونیک', 'Electronics'],
    'Animals': ['حیوانات', 'حیوانات', 'Animals'],
    'Animals & birds': ['حیوانات و پرندگان', 'حیوانات او مرغان', 'Animals & birds'],
    'Birds': ['پرندگان', 'مرغان', 'Birds'],
    'Family needs': ['نیازمندی‌های خانواده', 'د کورنۍ اړتیاوې', 'Family needs'],
    'Family Needs': ['نیازمندی‌های خانواده', 'د کورنۍ اړتیاوې', 'Family Needs'],
    'Sports': ['ورزش', 'ورزش', 'Sports'],
    'sports': ['ورزش', 'ورزش', 'Sports'],
    'Travel & Trips': ['سفر و سیاحت', 'سفر او سیاحت', 'Travel & Trips'],
    'Travel & Tripe': ['سفر و سیاحت', 'سفر او سیاحت', 'Travel & Trips'],
    'Travel & tripe': ['سفر و سیاحت', 'سفر او سیاحت', 'Travel & Trips'],
    'Number & Plates': ['شماره و پلاک', 'نمبر او پلیټونه', 'Number & Plates'],
    'Jobs': ['مشاغل', 'دندې', 'Jobs'],
    'Jobseeker': ['جوینده کار', 'د دندې لټوونکی', 'Jobseeker'],
    'Kids': ['کودکان', 'ماشومان', 'Kids'],
    'Cars': ['خودروها', 'موټرونه', 'Cars'],
    'Car showroom': ['نمایشگاه خودرو', 'د موټر ښودنه', 'Car showroom'],
    'Motorcycle': ['موتورسیکلت', 'موتر سایکل', 'Motorcycle'],
    'Rent Cars': ['اجاره خودرو', 'د موټر کرایه', 'Rent Cars'],
    'Heavy equipment': ['تجهیزات سنگین', 'درانه تجهیزات', 'Heavy equipment'],
    'Offshore Tools': ['ابزارهای دریایی', 'د سمندر تجهیزات', 'Offshore Tools'],
    'Spare Parts': ['قطعات یدکی', 'یدکي پرزې', 'Spare Parts'],
    'Property': ['ملک', 'جایداد', 'Property'],
    'Lands': ['زمین‌ها', 'ځمکې', 'Lands'],
    'Furniture': ['مبلمان', 'فرنیچر', 'Furniture'],
    'Air Condition': ['تهویه مطبوع', 'د هوا کنډیشن', 'Air Condition'],
    'Pest Control': ['مبارزه با آفت', 'د آفت ضد', 'Pest Control'],
    'Cleaning Services': ['خدمات نظافت', 'د پاکولو خدمات', 'Cleaning Services'],
    'Construction': ['ساختمان‌سازی', 'ساختماني کار', 'Construction'],
    'Moving Furniture': ['جابجایی مبلمان', 'د فرنیچر لیږد', 'Moving Furniture'],
    'Maintenance Service': ['خدمات نگهداری', 'د ساتنې خدمات', 'Maintenance Service'],
    'Men stuff': ['لوازم مردانه', 'د نارینه شیان', 'Men stuff'],
    'Women stuff': ['لوازم زنانه', 'د ښځینه شیان', 'Women stuff'],
    'Kids stuff': ['لوازم کودک', 'د ماشومانو شیان', 'Kids stuff'],
    'Gift & Flower': ['هدیه و گل', 'تحفه او ګل', 'Gift & Flower'],
    'Foods': ['مواد غذایی', 'خوراکي توکي', 'Foods'],
    'Mobiles': ['موبایل‌ها', 'موبایلونه', 'Mobiles'],
    'Home Appliances': ['وسایل خانگی', 'د کور وسایل', 'Home Appliances'],
    'Camera & Video': ['دوربین و ویدیو', 'کامره او ویډیو', 'Camera & Video'],
    'Electronic games': ['بازی‌های الکترونیکی', 'برقي لوبې', 'Electronic games'],
    'Health': ['سلامت', 'روغتیا', 'Health'],
    'Sport & Fitness': ['ورزش و تناسب اندام', 'ورزش او فټنس', 'Sport & Fitness'],
    'Smart & Bicycle': ['هوشمند و دوچرخه', 'سمارټ او بایسکل', 'Smart & Bicycle'],
    'Tourism': ['گردشگری', 'سیلاني', 'Tourism'],
    'Trips & Camping': ['سفر و کمپینگ', 'سفر او کیمپ', 'Trips & Camping'],
    'Mobile Number': ['شماره موبایل', 'د موبایل نمبر', 'Mobile Number'],
    'Car Plates': ['پلاک خودرو', 'د موټر پلیټ', 'Car Plates'],
    'Driving': ['رانندگی', 'ډرېورۍ', 'Driving'],
    'Engineering': ['مهندسی', 'انجینري', 'Engineering'],
    'Teacher': ['معلم', 'ښوونکی', 'Teacher'],
    'Media': ['رسانه', 'رسنیو', 'Media'],
    'Accounting': ['حسابداری', 'حسابداري', 'Accounting'],
    'Healthcare/Medical': ['بهداشت/پزشکی', 'روغتیا/طبي', 'Healthcare/Medical'],
    'Law/Legal': ['حقوق/قانونی', 'قانون/قانوني', 'Law/Legal'],
    'Salon & Spa': ['سالن و اسپا', 'سلامون او سپا', 'Salon & Spa'],
    'Design': ['طراحی', 'ډیزاین', 'Design'],
    'Management': ['مدیریت', 'مدیریت', 'Management'],
    'Safety': ['ایمنی', 'خوندیتوب', 'Safety'],
    'Cook': ['آشپز', 'پخل', 'Cook'],
    'Sedan': ['سدان', 'سیډان', 'Sedan'],
    'SUV': ['شاسی‌بلند', 'ایس‌یو‌وي', 'SUV'],
    'Hatchback': ['هاچ‌بک', 'هاچ‌بک', 'Hatchback'],
    'Coupe': ['کوپه', 'کوپه', 'Coupe'],
    'Convertible': ['روباز', 'کنورتیبل', 'Convertible'],
    'Pickup Truck': ['کامیونت', 'پیک‌آپ ټرک', 'Pickup Truck'],
    'Minivan': ['مینی‌ون', 'مینی‌ون', 'Minivan'],
    'Station Wagon': ['استیشن واگن', 'سټیشن واګن', 'Station Wagon'],
    'Sports Car': ['خودرو ورزشی', 'سپورتي موټر', 'Sports Car'],
    'Diesel': ['دیزل', 'ډیزل', 'Diesel'],
    'Hybrid/Electric': ['هیبریدی/برقی', 'هایبرډ/برقي', 'Hybrid/Electric'],
    'Luxury Car': ['خودرو لوکس', 'لوکس موټر', 'Luxury Car'],
    'Plumber Services': ['خدمات لوله‌کشی', 'د پایپ کار خدمات', 'Plumber Services'],
    'Best local cooker': ['بهترین اجاق محلی', 'بهترین محلي ککر', 'Best local cooker'],
    'Director Manager': ['مدیر اجرایی', 'رئیس مدیر', 'Director Manager'],
    'Studio for rent in Kabul': [
      'استودیو برای اجاره در کابل',
      'د کابل لپاره د استودیو کرایه',
      'Studio for rent in Kabul',
    ],
    'Shops and offices in Herat': [
      'مغازه‌ها و دفاتر در هرات',
      'په هرات کې دوکانونه او دفترونه',
      'Shops and offices in Herat',
    ],
    'Half villa for rent in Kandahar': [
      'نصف ویلا برای اجاره در قندهار',
      'په کندهار کې د نیمه ویلا کرایه',
      'Half villa for rent in Kandahar',
    ],
    'Car upholstery and tailoring': [
      'تزئین و دوخت صندلی خودرو',
      'د موټر د څوکۍ ډیزاین او ګنډل',
      'Car upholstery and tailoring',
    ],
    'New electric motorcycles': [
      'موتورسیکلت‌های برقی جدید',
      'د برقي موتر سایکلونو نوي ماډلونه',
      'New electric motorcycles',
    ],
    'Kabul Car Care': ['خدمات مراقبت خودرو کابل', 'د کابل د موټر پاملرنه', 'Kabul Car Care'],

    // Create-ad flow and form fields.
    'Place an Ad': ['آگهی بگذارید', 'اعلان جوړ کړئ', 'Place an Ad'],
    'What are you listing?': ['چه چیزی را آگهی می‌کنید؟', 'څه شی اعلان کوئ؟', 'What are you listing?'],
    'Choose the category that your ad fits into.': [
      'دسته‌ای را انتخاب کنید که آگهی شما در آن قرار می‌گیرد.',
      'هغه کټګوري غوره کړئ چې ستاسو اعلان ورسره سمون خوري.',
      'Choose the category that your ad fits into.',
    ],
    'Now choose the right category for your ad:': [
      'دسته مناسب برای آگهی خود را انتخاب کنید:',
      'د خپل اعلان لپاره سمه کټګوري غوره کړئ:',
      'Now choose the right category for your ad:',
    ],
    'Tell us about your car': ['درباره خودرو خود توضیح دهید', 'د خپل موټر په اړه ولیکئ', 'Tell us about your car'],
    'Tell us about your Mobile': ['درباره موبایل خود توضیح دهید', 'د خپل موبایل په اړه ولیکئ', 'Tell us about your Mobile'],
    'Tell us about your Hen': ['درباره مرغ خود توضیح دهید', 'د خپل چرګ په اړه ولیکئ', 'Tell us about your Hen'],
    'Tell us about your Toy': ['درباره اسباب‌بازی خود توضیح دهید', 'د خپل لوبل په اړه ولیکئ', 'Tell us about your Toy'],
    'Tell us about your Cook': ['درباره شغل آشپزی خود توضیح دهید', 'د پخلي کار په اړه ولیکئ', 'Tell us about your Cook'],
    'Tell us about your Number Plate': ['درباره پلاک خود توضیح دهید', 'د خپل نمبر پلیټ په اړه ولیکئ', 'Tell us about your Number Plate'],
    'Tell us about your Apartment': ['درباره آپارتمان خود توضیح دهید', 'د خپل اپارتمان په اړه ولیکئ', 'Tell us about your Apartment'],
    'Tell us about your Roof Waterproofing': [
      'درباره عایق‌کاری سقف خود توضیح دهید',
      'د خپل چت د اوبو ضد کولو په اړه ولیکئ',
      'Tell us about your Roof Waterproofing',
    ],
    'Title': ['عنوان', 'سرلیک', 'Title'],
    'Price': ['قیمت', 'بیه', 'Price'],
    'Description': ['توضیحات', 'تفصیل', 'Description'],
    'Contact Information': ['اطلاعات تماس', 'د تماس معلومات', 'Contact Information'],
    'Name': ['نام', 'نوم', 'Name'],
    'Phone Number': ['شماره تلفن', 'د تلیفون نمبر', 'Phone Number'],
    'Allow WhatsApp contact': ['اجازه تماس از طریق واتساپ', 'د واټس‌اپ له لارې د تماس اجازه', 'Allow WhatsApp contact'],
    'Post Your Add': ['انتشار آگهی', 'اعلان خپر کړئ', 'Post Your Add'],
    'Gender': ['جنسیت', 'جنسیت', 'Gender'],
    'Male': ['مرد', 'نارینه', 'Male'],
    'Female': ['زن', 'ښځینه', 'Female'],
    'Age': ['سن', 'عمر', 'Age'],
    'Car Model': ['مدل خودرو', 'د موټر ماډل', 'Car Model'],
    'Registered In': ['محل ثبت', 'د ثبت ځای', 'Registered In'],
    'Body Color': ['رنگ بدنه', 'د بدن رنګ', 'Body Color'],
    'KM’S Driven': ['کیلومتر طی‌شده', 'طی شوی کیلومتر', 'Kilometers driven'],
    'Is your Car Insured': ['آیا خودروی شما بیمه است؟', 'ایا ستاسو موټر بیمه دی؟', 'Is your car insured?'],
    'Engine Type': ['نوع موتور', 'د انجن ډول', 'Engine Type'],
    'Brand': ['برند', 'برند', 'Brand'],
    'Condition': ['وضعیت', 'حالت', 'Condition'],
    'New': ['جدید', 'نوی', 'New'],
    'Old': ['قدیمی', 'زاړ', 'Old'],
    'Storage Capacity': ['ظرفیت ذخیره‌سازی', 'د ذخیره ظرفیت', 'Storage Capacity'],
    'Camera Resolution': ['رزولوشن دوربین', 'د کامرې ریزولوشن', 'Camera Resolution'],
    'SIM Type': ['نوع سیم‌کارت', 'د سم کارت ډول', 'SIM Type'],
    'Plate Code': ['کد پلاک', 'د پلیټ کوډ', 'Plate Code'],
    'Plate Number': ['شماره پلاک', 'د پلیټ نمبر', 'Plate Number'],
    'Classic Design': ['طراحی کلاسیک', 'کلاسیک ډیزاین', 'Classic Design'],
    'New Design': ['طراحی جدید', 'نوی ډیزاین', 'New Design'],
    'Size': ['اندازه', 'اندازه', 'Size'],
    'Total Closing Fee': ['هزینه نهایی', 'د پای ټول فیس', 'Total Closing Fee'],
    'Bedrooms': ['اتاق‌خواب‌ها', 'د خوب خونې', 'Bedrooms'],
    'Bathrooms': ['حمام‌ها', 'د حمام خونې', 'Bathrooms'],
    'Ready by': ['آماده تا', 'آماده تر', 'Ready by'],
    'Is it furnished?': ['آیا مبله است؟', 'ایا فرنش دی؟', 'Is it furnished?'],
    'Property Reference ID': ['شناسه مرجع ملک', 'د جایداد د حوالې آی‌ڈی', 'Property Reference ID'],
    'Buyer Transfer Fee': ['هزینه انتقال خریدار', 'د خریدار د لیږد فیس', 'Buyer Transfer Fee'],
    'Seller Transfer Fee': ['هزینه انتقال فروشنده', 'د پلورونکي د لیږد فیس', 'Seller Transfer Fee'],
    'Maintenance Fee': ['هزینه نگهداری', 'د ساتنې فیس', 'Maintenance Fee'],
    'Job Title': ['عنوان شغل', 'د دندې سرلیک', 'Job Title'],
    'Job Rule': ['نقش شغلی', 'د دندې رول', 'Job Role'],
    'Industry': ['صنعت', 'صنعت', 'Industry'],
    'Career Level': ['سطح شغلی', 'د کاري کچه', 'Career Level'],
    'Employment Type': ['نوع استخدام', 'د کار ډول', 'Employment Type'],
    'Remote Job': ['کار از راه دور', 'له لرې کار', 'Remote Job'],
    'Minimum Work Experience': ['حداقل سابقه کار', 'حد اقل کاري تجربه', 'Minimum Work Experience'],
    'Minimum Eduction Level': ['حداقل سطح تحصیلات', 'حد اقل د زده‌کړو کچه', 'Minimum Education Level'],
    'Minimum Education Level': ['حداقل سطح تحصیلات', 'حد اقل د زده‌کړو کچه', 'Minimum Education Level'],
    'When User match these key skills, they will be on top of your applicants list': [
      'هنگامی که کاربر این مهارت‌های کلیدی را داشته باشد، در صدر فهرست متقاضیان قرار می‌گیرد',
      'کله چې کارکوونکی دا مهم مهارتونه ولري، د درخواست کوونکو په سر کې راځي',
      'When a user matches these key skills, they will appear at the top of your applicants list',
    ],
    'Skill 1': ['مهارت ۱', 'مهارت ۱', 'Skill 1'],
    'Skill 2': ['مهارت ۲', 'مهارت ۲', 'Skill 2'],
    'Skill 3': ['مهارت ۳', 'مهارت ۳', 'Skill 3'],
    'Skill 4': ['مهارت ۴', 'مهارت ۴', 'Skill 4'],
    'CV Required': ['نیاز به رزومه', 'رزومې ته اړتیا', 'CV Required'],
    'Monthly Salary': ['حقوق ماهانه', 'میاشتنی معاش', 'Monthly Salary'],
    'Company Name': ['نام شرکت', 'د شرکت نوم', 'Company Name'],
    'Hide Company Name': ['پنهان کردن نام شرکت', 'د شرکت نوم پټ کړئ', 'Hide Company Name'],
    'Company Size': ['اندازه شرکت', 'د شرکت اندازه', 'Company Size'],
    'Benefits': ['مزایا', 'ګټې', 'Benefits'],
    'Optional*': ['اختیاری*', 'اختياري*', 'Optional*'],
    'Health Insurance': ['بیمه درمانی', 'د روغتیا بیمه', 'Health Insurance'],
    'Company Visa': ['ویزای شرکتی', 'د شرکت ویزه', 'Company Visa'],
    'Accommodation': ['اقامت', 'استوګنه', 'Accommodation'],
    'Commission': ['کمیسیون', 'کمیسون', 'Commission'],
    'As Per Afghan Law': ['مطابق قانون افغانستان', 'د افغانستان د قانون مطابق', 'As Per Afghan Law'],
    'Pick Color': ['انتخاب رنگ', 'د رنګ انتخاب', 'Pick Color'],

    // Property amenities.
    'Maids Room': ['اتاق خدمتکار', 'د خدمتګار خونه', 'Maid’s Room'],
    'Study': ['اتاق مطالعه', 'د مطالعې خونه', 'Study'],
    'Waste Disposal': ['دفع زباله', 'د کثافاتو لرې کول', 'Waste Disposal'],
    'Shared Kitchen': ['آشپزخانه مشترک', 'شریکه پخلنځی', 'Shared Kitchen'],
    'Security': ['امنیت', 'امنیت', 'Security'],
    'Maid Service': ['خدمت خدمتکار', 'د خدمتګار خدمت', 'Maid Service'],
    'Central A/C % Heating': ['تهویه مرکزی و گرمایش', 'مرکزي کنډیشن او ګرمۍ', 'Central A/C & Heating'],
    'Concierge Service': ['خدمت نگهبانی', 'د مهمان خدمت', 'Concierge Service'],
    'Shared Spa': ['اسپای مشترک', 'شریک سپا', 'Shared Spa'],
    'Shared Gym': ['باشگاه مشترک', 'شریک جیم', 'Shared Gym'],
    'Prayer Room': ['اتاق دعا', 'د لمانځه خونه', 'Prayer Room'],
    'Laundry Room': ['اتاق رخت‌شویی', 'د جامو مینځلو خونه', 'Laundry Room'],
    'Balcony': ['بالکن', 'بالکني', 'Balcony'],
    'Private Garden': ['باغ خصوصی', 'خصوصي باغ', 'Private Garden'],
    'Private Pool': ['استخر خصوصی', 'خصوصي لامبو حوض', 'Private Pool'],
    'Private Gym': ['باشگاه خصوصی', 'خصوصي جیم', 'Private Gym'],
    'Private Jacuzzi': ['جکوزی خصوصی', 'خصوصي جکوزي', 'Private Jacuzzi'],
    'Shared Pool': ['استخر مشترک', 'شریک لامبو حوض', 'Shared Pool'],
    'Covered Parking': ['پارکینگ سرپوشیده', 'پوښلی پارکینګ', 'Covered Parking'],
    'View Of Water Service': ['خدمات منظره آب', 'د اوبو لید خدمت', 'Water View Service'],
    'Kids Play Area': ['محل بازی کودکان', 'د ماشومانو د لوبو ځای', 'Kids Play Area'],
    'Storage Areas': ['محل‌های ذخیره‌سازی', 'د ذخیره ځایونه', 'Storage Areas'],
    'Maintenance Staff': ['کارکنان نگهداری', 'د ساتنې کارکوونکي', 'Maintenance Staff'],
    'ATM Facility': ['دستگاه خودپرداز', 'د ATM خدمت', 'ATM Facility'],

    // Listing cards, dialogs and notifications.
    'Edit Add': ['ویرایش آگهی', 'اعلان سم کړئ', 'Edit Add'],
    'Delete Add': ['حذف آگهی', 'اعلان حذف کړئ', 'Delete Add'],
    'Are you sure you want to delete this ad?': [
      'آیا مطمئن هستید که می‌خواهید این آگهی را حذف کنید؟',
      'ایا ډاډه یاست چې دا اعلان حذف کړئ؟',
      'Are you sure you want to delete this ad?',
    ],
    'All Ads(1200)': ['همه آگهی‌ها (۱۲۰۰)', 'ټول اعلانونه (۱۲۰۰)', 'All Ads (1200)'],
    '(1200 Ads)': ['(۱۲۰۰ آگهی)', '(۱۲۰۰ اعلانونه)', '(1200 Ads)'],
    '12 Chats': ['۱۲ گفتگو', '۱۲ چیټونه', '12 Chats'],
    '05 Calls': ['۵ تماس', '۵ تماسونه', '5 Calls'],
    '12 Messages': ['۱۲ پیام', '۱۲ پیغامونه', '12 Messages'],
    'Active From 03 jun to 03 july': [
      'فعال از ۳ جون تا ۳ جولای',
      'فعال له ۳ جون تر ۳ جولای',
      'Active from 03 Jun to 03 Jul',
    ],
    '34 min ago': ['۳۴ دقیقه پیش', '۳۴ دقیقې مخکې', '34 min ago'],
    '123000 km': ['۱۲۳٬۰۰۰ کیلومتر', '۱۲۳٬۰۰۰ کیلومتر', '123,000 km'],
    '80 meter': ['۸۰ متر', '۸۰ متر', '80 m'],
    'Automatic': ['اتوماتیک', 'اتوماتیک', 'Automatic'],
    'Please fill in this field': ['لطفاً این قسمت را پر کنید', 'مهرباني وکړئ دا برخه ډکه کړئ', 'Please fill in this field'],
    'Please enter a valid phone number': [
      'لطفاً شماره تلفن معتبر وارد کنید',
      'مهرباني وکړئ سم د تلیفون نمبر ولیکن',
      'Please enter a valid phone number',
    ],

    // Design system, appearance and reusable state views.
    'Appearance': ['ظاهر', 'بڼه', 'Appearance'],
    'System': ['سيستم', 'سیستم', 'System'],
    'Light': ['روشن', 'روښانه', 'Light'],
    'Dark': ['تيره', 'تور', 'Dark'],
    'System theme': ['ظاهر سيستم', 'د سیستم بڼه', 'System theme'],
    'Light theme': ['ظاهر روشن', 'روښانه بڼه', 'Light theme'],
    'Dark theme': ['ظاهر تيره', 'تور بڼه', 'Dark theme'],
    'Loading': ['در حال بارگذاری', 'بارول', 'Loading'],
    'No items found': ['عنصری یافت نشد', 'هیڅ شی نه دی موندل شوی', 'No items found'],
    'No categories': ['دسته‌ای وجود ندارد', 'کټګورۍ نشته', 'No categories'],
    'No advertisements yet': ['هنوز آگهی‌ای وجود ندارد', 'لا تر اوسه اعلانونه نشته', 'No advertisements yet'],
    'Something went wrong': ['خطایی رخ داد', 'کوم څه سم نه دي', 'Something went wrong'],
    'Unable to load advertisements': [
      'بارگذاری آگهی‌ها ممکن نشد',
      'اعلانونه نه شي لوستل کېدای',
      'Unable to load advertisements',
    ],
    'Try again': ['دوباره تلاش کنید', 'بیاهم هڅه وکړئ', 'Try again'],
    'Success': ['با موفقیت', 'بريالی', 'Success'],
    'Filter': ['فیلتر', 'فلتر', 'Filter'],
    'Menu': ['منو', 'مینو', 'Menu'],
    'Search': ['جستجو', 'لټون', 'Search'],
    'No results': ['نتیجه‌ای یافت نشد', 'پايله نشته', 'No results'],
  };

  static TextStyle textStyle(
    BuildContext context, {
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    Paint? foreground,
    double? letterSpacing,
    TextDecoration? decoration,
    Color? decorationColor,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final isRtl = Directionality.maybeOf(context) == TextDirection.rtl;

    Color? resolveColor(Color? value) {
      if (value == null) return null;
      if (value == AppColors.titleColor) return scheme.onSurface;
      if (value == AppColors.subtitleColor ||
          value == AppColors.textFieldhintColor ||
          value == AppColors.unSelectedTabColor) {
        return scheme.onSurfaceVariant;
      }
      if (value == AppColors.primaryColor ||
          value == AppColors.primaryDarkColor) {
        return scheme.primary;
      }
      if (value == AppColors.redColor) return scheme.error;
      if (value == AppColors.accentColor || value == AppColors.yellowColor) {
        return scheme.secondary;
      }
      if (value == AppColors.textFieldBorderColor) {
        return scheme.outlineVariant;
      }
      if (value == AppColors.backgroundColor ||
          value == AppColors.cardColor ||
          value == AppColors.surfaceColor ||
          value == AppColors.textFieldFillColor) {
        return scheme.surface;
      }
      return value;
    }

    // TextStyle forbids supplying both color and foreground. Keep the
    // foreground path intact when a caller provides a custom paint.
    final resolvedColor = foreground == null
        ? resolveColor(color) ?? scheme.onSurface
        : null;
    final resolvedDecorationColor =
        resolveColor(decorationColor) ?? resolvedColor;
    final resolvedFontSize = fontSize ?? 14;
    final resolvedFontWeight = fontWeight ?? FontWeight.w400;
    final style = isRtl
        ? GoogleFonts.notoSansArabic(
            fontSize: resolvedFontSize,
            fontWeight: resolvedFontWeight,
            height: height,
            foreground: foreground,
            letterSpacing: letterSpacing,
            decoration: decoration,
          )
        : GoogleFonts.inter(
            fontSize: resolvedFontSize,
            fontWeight: resolvedFontWeight,
            height: height,
            foreground: foreground,
            letterSpacing: letterSpacing,
            decoration: decoration,
          );

    return style.copyWith(
      color: resolvedColor,
      decorationColor: resolvedDecorationColor,
    );
  }

  static String translate(String? value, BuildContext context) {
    final locale = Localizations.maybeLocaleOf(context);
    return translateForLanguage(value, locale?.languageCode ?? 'en');
  }

  static String translateForLanguage(String? value, String languageCode) {
    if (value == null) return '';
    final translations = _translations[value];
    if (translations == null) return value;

    if (languageCode == 'fa') return translations[0];
    if (languageCode == 'ps') return translations[1];
    return translations[2];
  }
}

extension AppLocalizedString on String {
  String tr(BuildContext context) => AppLocalization.translate(this, context);
}
