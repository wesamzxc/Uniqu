import 'package:flutter/material.dart';

import '../core/appearance.dart';
import '../widgets/account_layout.dart';

class AccountInfo extends StatelessWidget {
  const AccountInfo({super.key, this.privacy = false});
  final bool privacy;

  @override
  Widget build(BuildContext context) {
    final sections = privacy
        ? const {
            'الشروط والأحكام': [
              'دورنا: التطبيق منصة إعلانات فقط؛ لسنا طرفاً في أي عملية بيع أو شراء ولا نضمن جودة المنتجات أو مصداقية المستخدمين.',
              'إخلاء المسؤولية: التطبيق غير مسؤول نهائياً عن أي عمليات تحويلات مالية أو خلافات بين البائع والمشتري.',
              'الأمان: جميع التعاملات تتم على مسؤوليتك الشخصية. ننصح بالمعاينة والتسليم يداً بيد داخل الحرم الجامعي وعدم التحويل المسبق.',
              'المحتوى: يُمنع نشر إعلانات وهمية أو مخالفة لأنظمة الجامعة، ويحق لنا حذف أي إعلان أو حظر أي حساب دون إشعار.',
            ],
            'سياسة الخصوصية': [
              'بياناتك: نجمع فقط المعلومات الأساسية لتشغيل حسابك (الاسم، البريد الجامعي، ورقم التواصل الذي تضيفه في إعلانك).',
              'السرية: رقمك يظهر في إعلاناتك فقط لتسهيل البيع، ولا نشارك بياناتك مع أي طرف خارجي.',
              'التحكم: يمكنك تعديل بياناتك أو حذف إعلاناتك وحسابك في أي وقت.',
            ],
          }
        : const {
            'كيف أشتري؟': [
              'تصفّح إعلانات فرعك، وافتح المنتج لمعرفة حالته وسعره. تواصل مع البائع عبر واتساب للاتفاق على التفاصيل.',
            ],
            'كيف أبيع؟': [
              'أنشئ حسابًا ببريدك الجامعي، ثم أضف صور الغرض وفئته وسعره ووصفه. عند إتمام البيع علّم إعلانك بأنه تم البيع.',
            ],
            'وش يعني التحقق بالبريد؟': [
              'رمز البريد يؤكد وصول الطالب إلى بريده الجامعي. عاين الغرض بنفسك واتفق على التسليم يدًا بيد داخل الحرم الجامعي.',
            ],
          };
    return AccountLayout(
      menu: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeading(
            privacy ? 'الشروط وسياسة الخصوصية' : 'عن Uniqu',
            subtitle: privacy ? null : 'سوق يقرّب طلاب جامعة أم القرى من بعض.',
          ),
          for (final section in sections.entries) ...[
            const SizedBox(height: 24),
            Text(
              section.key,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: context.heading,
              ),
            ),
            for (final paragraph in section.value)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  paragraph,
                  style: TextStyle(
                    fontSize: 16,
                    color: context.colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
