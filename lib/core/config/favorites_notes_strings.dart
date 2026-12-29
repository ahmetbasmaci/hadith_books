/// Bilingual strings for Favorite Folders and Personal Hadith Notes.
class FavoritesNotesStrings {
  FavoritesNotesStrings._();

  static String allTab(bool isArabic) => isArabic ? 'الكل' : 'All';
  static String myNotesTab(bool isArabic) => isArabic ? 'ملاحظاتي' : 'My Notes';
  static String defaultFolderName(bool isArabic) => isArabic ? 'عام' : 'General';
  static String newFolder(bool isArabic) => isArabic ? 'مجلد جديد' : 'New Folder';
  static String renameFolder(bool isArabic) => isArabic ? 'إعادة تسمية المجلد' : 'Rename Folder';
  static String deleteFolder(bool isArabic) => isArabic ? 'حذف المجلد' : 'Delete Folder';
  static String deleteFolderConfirm(String name, bool isArabic) => isArabic
      ? 'سيتم نقل الأحاديث الموجودة في "$name" إلى مجلد "عام". هل تريد المتابعة؟'
      : 'Hadiths inside "$name" will be moved to "General". Continue?';

  static String folderNameHint(bool isArabic) =>
      isArabic ? 'اسم المجلد (مثال: للحفظ)' : 'Folder name (e.g. Memorization)';

  static String folderSuggestionsLabel(bool isArabic) =>
      isArabic ? 'اقتراحات سريعة' : 'Quick Suggestions';

  static List<String> starterFolders(bool isArabic) => isArabic
      ? const ['للحفظ', 'للخطب', 'الأخلاق', 'الأذكار']
      : const ['Memorize', 'Sermons', 'Manners', 'Remembrance'];

  static String moveToFolderTitle(bool isArabic) =>
      isArabic ? 'نقل إلى مجلد' : 'Move to Folder';

  static String movedToFolderToast(String name, bool isArabic) =>
      isArabic ? 'تم النقل إلى مجلد "$name"' : 'Moved to "$name"';

  static String folderCreatedToast(bool isArabic) =>
      isArabic ? 'تم إنشاء المجلد' : 'Folder created';

  static String folderDeletedToast(bool isArabic) =>
      isArabic ? 'تم حذف المجلد' : 'Folder deleted';

  static String folderTooltip(bool isArabic) =>
      isArabic ? 'نقل لمجلد' : 'Move to folder';

  static String emptyFavoritesTitle(bool isArabic) =>
      isArabic ? 'لا توجد أحاديث في المفضلة بعد' : 'No favorite hadiths yet';

  static String emptyFavoritesSubtitle(bool isArabic) => isArabic
      ? 'اضغط على أيقونة القلب داخل أي حديث لحفظه هنا والعودة إليه بسهولة.'
      : 'Tap the heart icon on any hadith to save it here for quick access.';

  static String emptyFolderTitle(String name, bool isArabic) =>
      isArabic ? 'المجلد "$name" فارغ' : 'Folder "$name" is empty';

  static String emptyFolderSubtitle(bool isArabic) => isArabic
      ? 'اضغط على أيقونة المجلد بجانب القلب لنقل أي حديث مفضل إلى هنا.'
      : 'Tap the folder icon next to the heart on a favorite hadith to move it here.';

  static String emptyNotesTitle(bool isArabic) =>
      isArabic ? 'لا توجد ملاحظات شخصية بعد' : 'No personal notes yet';

  static String emptyNotesSubtitle(bool isArabic) => isArabic
      ? 'اضغط على أيقونة الملاحظة داخل أي حديث لتدوين فوائدك وتأملاتك.'
      : 'Tap the note icon on any hadith to record your reflections.';

  // Notes
  static String noteButtonTooltip(bool isArabic) =>
      isArabic ? 'ملاحظة شخصية' : 'Personal note';

  static String addNoteTitle(bool isArabic) =>
      isArabic ? 'إضافة ملاحظة' : 'Add Note';

  static String editNoteTitle(bool isArabic) =>
      isArabic ? 'تعديل الملاحظة' : 'Edit Note';

  static String noteHint(bool isArabic) =>
      isArabic ? 'اكتب فائدتك أو ملاحظتك على هذا الحديث...' : 'Write your reflection or note on this hadith...';

  static String myNoteLabel(bool isArabic) =>
      isArabic ? 'ملاحظتي' : 'My Note';

  static String save(bool isArabic) => isArabic ? 'حفظ' : 'Save';
  static String delete(bool isArabic) => isArabic ? 'حذف' : 'Delete';
  static String cancel(bool isArabic) => isArabic ? 'إلغاء' : 'Cancel';

  static String noteSavedToast(bool isArabic) =>
      isArabic ? 'تم حفظ الملاحظة' : 'Note saved';

  static String noteDeletedToast(bool isArabic) =>
      isArabic ? 'تم حذف الملاحظة' : 'Note deleted';
}
