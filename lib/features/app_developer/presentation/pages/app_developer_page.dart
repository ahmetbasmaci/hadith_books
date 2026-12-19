import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../config/local/l10n.dart';
import '../../../../core/core.dart';
import '../../../features.dart';

class AppDeveloperPage extends StatefulWidget {
  const AppDeveloperPage({super.key});

  @override
  State<AppDeveloperPage> createState() => _AppDeveloperPageState();
}

class _AppDeveloperPageState extends State<AppDeveloperPage> {
  final _formKey = GlobalKey<FormState>();
  int _selectedTopicIndex = 0;

  List<String> _topics(BuildContext context) {
    if (context.isArabicLang) {
      return ['اقتراح', 'ملاحظة أو خطأ', 'استفسار عام'];
    }
    return ['Suggestion', 'Bug Report', 'General Inquiry'];
  }

  Future<void> _openWhatsApp() async {
    final phone = AppConstants.developerWhatsapp.replaceAll(RegExp(r'[^0-9]'), '');
    final uri = Uri.parse('https://wa.me/$phone');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      PrinterHelper.printError('WhatsApp launch error: $e');
    }
  }

  void _submit(BuildContext context) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final topics = _topics(context);
    final topic = topics[_selectedTopicIndex.clamp(0, topics.length - 1)];
    context.read<AppDeveloperCubit>().sendMessageToDb(topic: topic);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final isArabic = context.isArabicLang;
    final topics = _topics(context);

    return BlocConsumer<AppDeveloperCubit, AppDeveloperState>(
      listener: (context, state) {
        if (state is AppDeveloperSuccesState) {
          ToatsHelper.success(
            isArabic
                ? 'تم فتح تطبيق البريد لإرسال رسالتك إلى فريق الدعم'
                : 'Mail app opened to send your message to our support team',
          );
        } else if (state is AppDeveloperErrorMessage) {
          ToatsHelper.error(
            isArabic
                ? 'تعذّر فتح تطبيق البريد، يمكنك التواصل معنا مباشرة أدناه'
                : 'Could not open mail app. Please use the direct contact options below.',
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<AppDeveloperCubit>();
        final isLoading = state is AppDeveloperLoadingState;

        return ListView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            AppSizes.screenPadding,
            AppSizes.mediumSpace,
            AppSizes.screenPadding,
            AppSizes.xxLargeSpace + 24,
          ),
          children: [
            // Hero intro card
            Container(
              padding: EdgeInsets.all(AppSizes.largeSpace),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppSizes.borderRadius),
                border: Border.all(color: colors.primary.withValues(alpha: 0.2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: context.isDark ? 0.25 : 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: context.isDark ? 0.18 : 0.1),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Image.asset(AppImages.appLogo, fit: BoxFit.contain),
                  ),
                  VerticalSpace.medium(),
                  Text(
                    isArabic
                        ? 'تواصل مع فريق دعم تطبيق موسوعة الأحاديث'
                        : 'Contact the Hadith Encyclopedia Support Team',
                    style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground, height: 1.4),
                    textAlign: TextAlign.center,
                  ),
                  VerticalSpace.small(),
                  Text(
                    AppStrings.of(context).aboutAppDiscreption,
                    style: AppStyles.small.copyWith(color: colors.natural, height: 1.7),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            VerticalSpace.large(),

            // Simple pleasant support form card
            Container(
              padding: EdgeInsets.all(AppSizes.largeSpace),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppSizes.borderRadius),
                border: Border.all(color: colors.natural.withValues(alpha: 0.18)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: context.isDark ? 0.25 : 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isArabic ? 'أرسل رسالتك' : 'Send us a message',
                      style: AppStyles.titleSmall.bold.copyWith(color: colors.onBackground),
                    ),
                    SizedBox(height: AppSizes.xsmallSpace),
                    Text(
                      isArabic
                          ? 'يسعدنا استقبال اقتراحاتكم وملاحظاتكم واستفساراتكم في أي وقت'
                          : 'We welcome your suggestions, feedback, and questions anytime',
                      style: AppStyles.small.copyWith(color: colors.natural, height: 1.5),
                    ),
                    VerticalSpace.medium(),
                    Wrap(
                      spacing: AppSizes.smallSpace,
                      runSpacing: AppSizes.smallSpace,
                      children: [
                        for (int i = 0; i < topics.length; i++)
                          ChoiceChip(
                            label: Text(
                              topics[i],
                              style: AppStyles.xSmall.bold.copyWith(
                                color: _selectedTopicIndex == i ? colors.primary : colors.natural,
                              ),
                            ),
                            selected: _selectedTopicIndex == i,
                            selectedColor: colors.primary.withValues(alpha: context.isDark ? 0.24 : 0.14),
                            backgroundColor: colors.background,
                            side: BorderSide(
                              color: _selectedTopicIndex == i
                                  ? colors.primary
                                  : colors.natural.withValues(alpha: 0.28),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 4),
                            ),
                            onSelected: (_) => setState(() => _selectedTopicIndex = i),
                          ),
                      ],
                    ),
                    VerticalSpace.medium(),
                    TextFormField(
                      controller: cubit.nameTxtCtr,
                      textInputAction: TextInputAction.next,
                      style: AppStyles.normal.copyWith(color: colors.onBackground),
                      decoration: InputDecoration(
                        labelText: isArabic ? 'الاسم' : 'Your Name',
                        hintText: isArabic ? 'اكتب اسمك الكريم' : 'Enter your name',
                        prefixIcon: Icon(Icons.person_outline_rounded, color: colors.secondary),
                        filled: true,
                        fillColor: colors.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 2),
                          borderSide: BorderSide(color: colors.natural.withValues(alpha: 0.25)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 2),
                          borderSide: BorderSide(color: colors.natural.withValues(alpha: 0.25)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 2),
                          borderSide: BorderSide(color: colors.primary, width: 1.5),
                        ),
                      ),
                    ),
                    VerticalSpace.medium(),
                    TextFormField(
                      controller: cubit.messageTxtCtr,
                      maxLines: 4,
                      minLines: 4,
                      style: AppStyles.normal.copyWith(color: colors.onBackground, height: 1.5),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return isArabic ? 'الرجاء كتابة رسالتك قبل الإرسال' : 'Please enter your message';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        labelText: isArabic ? 'الرسالة' : 'Message',
                        hintText: isArabic
                            ? 'اكتب رسالتك أو ملاحظتك لفريق الدعم...'
                            : 'Write your message for our support team...',
                        alignLabelWithHint: true,
                        filled: true,
                        fillColor: colors.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 2),
                          borderSide: BorderSide(color: colors.natural.withValues(alpha: 0.25)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 2),
                          borderSide: BorderSide(color: colors.natural.withValues(alpha: 0.25)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 2),
                          borderSide: BorderSide(color: colors.primary, width: 1.5),
                        ),
                      ),
                    ),
                    VerticalSpace.large(),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: isLoading ? null : () => _submit(context),
                        icon: isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.send_rounded, size: 20),
                        label: Text(
                          AppStrings.of(context).sendMessageToUs,
                          style: AppStyles.normal.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            VerticalSpace.large(),

            // Direct contact options
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => cubit.sendMessageToDb(topic: topics[_selectedTopicIndex]),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: AppSizes.mediumSpace + 2),
                      side: BorderSide(color: colors.secondary.withValues(alpha: 0.45)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 2),
                      ),
                      foregroundColor: colors.secondary,
                    ),
                    icon: const Icon(Icons.email_outlined, size: 20),
                    label: Text(
                      isArabic ? 'البريد الإلكتروني' : 'Email',
                      style: AppStyles.small.bold,
                    ),
                  ),
                ),
                HorizontalSpace.medium(),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _openWhatsApp,
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: AppSizes.mediumSpace + 2),
                      side: BorderSide(color: colors.success.withValues(alpha: 0.5)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 2),
                      ),
                      foregroundColor: colors.success,
                    ),
                    icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
                    label: Text(
                      isArabic ? 'واتساب' : 'WhatsApp',
                      style: AppStyles.small.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
