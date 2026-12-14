/// Simple English and Arabic localization helper.
///
/// Using a plain Dart class keeps localization easy to read and explain
/// without requiring code generation.
class AppStrings {
  final bool isArabic;

  const AppStrings(this.isArabic);

  String get appTitle => isArabic ? 'مكتبتي' : 'Kitabi Books';
  String get welcomeTitle =>
      isArabic ? 'أهلاً بك في مكتبتي' : 'Welcome to Kitabi';
  String get welcomeSubtitle => isArabic
      ? 'سجّل بياناتك لبدء استكشاف آلاف الكتب'
      : 'Sign in to explore thousands of books';

  // Login Form
  String get nameLabel => isArabic ? 'الاسم الكامل' : 'Full Name';
  String get nameHint =>
      isArabic ? 'أدخل اسمك (مثال: أحمد)' : 'Enter your name (e.g. Ahmed)';
  String get nameErrorEmpty =>
      isArabic ? 'من فضلك أدخل اسمك' : 'Please enter your name';
  String get nameErrorShort => isArabic
      ? 'يجب أن يكون الاسم حرفين على الأقل'
      : 'Name must be at least 2 characters';
  String get emailLabel => isArabic ? 'البريد الإلكتروني' : 'Email Address';
  String get emailHint => 'reader@example.com';
  String get emailErrorEmpty =>
      isArabic ? 'من فضلك أدخل البريد الإلكتروني' : 'Please enter your email';
  String get emailErrorInvalid => isArabic
      ? 'صيغة البريد الإلكتروني غير صحيحة'
      : 'Please enter a valid email address';
  String get getStarted => isArabic ? 'ابدأ القراءة' : 'Start Reading';

  // Home Screen
  String get discoverBooks => isArabic ? 'اكتشف الكتب' : 'Discover Books';
  String greeting(String name) =>
      isArabic ? 'أهلاً، $name 👋' : 'Hello, $name 👋';
  String get searchHint => isArabic
      ? 'ابحث باسم الكتاب أو المؤلف...'
      : 'Search by title or author...';
  String get featuredPicks => isArabic ? 'ترشيحات مميزة' : 'Featured Picks';
  String get allBooks => isArabic ? 'نتائج الكتب' : 'All Books';
  String get retry => isArabic ? 'إعادة المحاولة' : 'Try Again';
  String get noBooksFound => isArabic
      ? 'لم يتم العثور على كتب مطابقة لبحثك'
      : 'No books found matching your search';
  String get emptyHint => isArabic
      ? 'جرّب كلمة بحث أخرى أو اختر تصنيفاً مختلفاً'
      : 'Try a different keyword or select another category';
  String get loadingMore =>
      isArabic ? 'جاري تحميل المزيد...' : 'Loading more books...';
  String get paginationError => isArabic
      ? 'تعذر تحميل المزيد من الكتب'
      : 'Could not load more books';

  // Categories
  List<String> get categoryQueries => const [
        'flutter',
        'science',
        'history',
        'fiction',
        'programming',
      ];

  String categoryLabel(String query) {
    if (!isArabic) {
      return query[0].toUpperCase() + query.substring(1);
    }
    switch (query) {
      case 'flutter':
        return 'فلاتر';
      case 'science':
        return 'علوم';
      case 'history':
        return 'تاريخ';
      case 'fiction':
        return 'روايات';
      case 'programming':
        return 'برمجة';
      default:
        return query;
    }
  }

  // Details Screen
  String get bookDetails => isArabic ? 'تفاصيل الكتاب' : 'Book Details';
  String get unknownAuthor => isArabic ? 'مؤلف غير معروف' : 'Unknown Author';
  String get firstPublished => isArabic ? 'سنة النشر' : 'First Published';
  String get editions => isArabic ? 'الطبعات' : 'Editions';
  String get pages => isArabic ? 'الصفحات' : 'Pages';
  String get subjects => isArabic ? 'التصنيفات' : 'Subjects';
  String get addToFavorites =>
      isArabic ? 'إضافة للمفضلة' : 'Add to Favorites';
  String get removeFromFavorites =>
      isArabic ? 'إزالة من المفضلة' : 'Remove Favorite';
  String get personalNoteTitle =>
      isArabic ? 'ملاحظاتي على الكتاب' : 'My Reading Note';
  String get personalNoteHint => isArabic
      ? 'اكتب ملخصاً قصيراً أو رأيك في الكتاب...'
      : 'Write a short takeaway or review...';
  String get noteErrorEmpty => isArabic
      ? 'اكتب ملاحظة قبل الحفظ'
      : 'Please write a note before saving';
  String get saveNote => isArabic ? 'حفظ الملاحظة' : 'Save Note';
  String get noteSaved =>
      isArabic ? 'تم حفظ الملاحظة بنجاح!' : 'Note saved locally!';

  // Favorites Screen
  String get favorites => isArabic ? 'المفضلة' : 'Favorites';
  String get noFavorites =>
      isArabic ? 'قائمة المفضلة فارغة' : 'No favorite books yet';
  String get noFavoritesHint => isArabic
      ? 'اضغط على أيقونة القلب في أي كتاب لحفظه هنا'
      : 'Tap the heart icon on any book to save it here';

  // Settings Screen
  String get settings => isArabic ? 'الإعدادات' : 'Settings';
  String get readerProfile => isArabic ? 'ملف القارئ' : 'Reader Profile';
  String get darkMode => isArabic ? 'الوضع الداكن' : 'Dark Mode';
  String get arabicLanguage => isArabic ? 'اللغة العربية' : 'Arabic Language';
  String get aiSettings => isArabic ? 'إعدادات الذكاء الاصطناعي' : 'AI Assistant';
  String get geminiKeyLabel =>
      isArabic ? 'مفتاح Gemini API (اختياري)' : 'Gemini API Key (Optional)';
  String get geminiKeyHint => isArabic
      ? 'اتركه فارغاً لاستخدام الملخص الذكي التلقائي'
      : 'Leave empty to use built-in smart insights';
  String get saveKey => isArabic ? 'حفظ المفتاح' : 'Save Key';
  String get keySaved => isArabic ? 'تم حفظ المفتاح' : 'API key saved';
  String get logout => isArabic ? 'تسجيل الخروج' : 'Logout';

  // AI Assistant
  String get askAi => isArabic ? 'اسأل الذكاء الاصطناعي' : 'Ask AI';
  String get aiAssistantTitle =>
      isArabic ? 'مساعد القراءة الذكي' : 'Smart Book AI Assistant';
  String get aiPromptHint => isArabic
      ? 'اسأل عن فكرة الكتاب أو اطلب ترشيحاً...'
      : 'Ask about this book or request recommendations...';
  String get send => isArabic ? 'إرسال' : 'Send';
  String get aiThinking =>
      isArabic ? 'جاري التفكير...' : 'Thinking...';
  String get aiDefaultQuestion => isArabic
      ? 'لخّص لي فكرة هذا الكتاب ولماذا يستحق القراءة؟'
      : 'Summarize what this book is about and why it is worth reading.';

  // Network Errors
  String get errNoInternet => isArabic
      ? 'لا يوجد اتصال بالإنترنت. تأكد من الشبكة وحاول مجدداً.'
      : 'No internet connection. Please check your network and try again.';
  String get errTimeout => isArabic
      ? 'انتهت مهلة الاتصال بالخادم. حاول مرة أخرى.'
      : 'Connection timed out. Please try again.';
  String errServer(int? code) => isArabic
      ? 'خطأ من الخادم (${code ?? 'غير معروف'}). حاول لاحقاً.'
      : 'Server error (${code ?? 'unknown'}). Please try again later.';
  String get errUnknown => isArabic
      ? 'حدث خطأ غير متوقع أثناء جلب البيانات.'
      : 'An unexpected error occurred while fetching data.';
}
