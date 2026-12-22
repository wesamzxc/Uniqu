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
              'أنشئ حسابًا ببريدك الجامعي، ثم أضف صور الغرض وفئته وسعره ووصفه. عند إتمام البيع احذف إعلانك من إعلاناتي.',
            ],
            'وش يعني التحقق بالبريد؟': [
              'رابط التحقق يؤكد وصول الطالب إلى بريده الجامعي. عاين الغرض بنفسك واتفق على التسليم يدًا بيد داخل الحرم الجامعي.',
            ],
          };
    final headingColor = context.dark
        ? const Color(0xFFA8CD9F)
        : const Color(0xFF356143);
    final bodyStyle = TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.normal,
      color: context.dark ? const Color(0xFFE5EBE6) : const Color(0xFF141414),
      height: 1.6,
    );
    return AccountLayout(
      menu: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!privacy) ...[
            PageHeading('عن Uniqu', color: headingColor),
            const SizedBox(height: 8),
            Text('سوق يقرّب طلاب جامعة أم القرى من بعض.', style: bodyStyle),
          ],
          for (final section in sections.entries) ...[
            if (!privacy || section.key != sections.keys.first)
              const SizedBox(height: 24),
            Text(
              section.key,
              style: TextStyle(
                fontSize: privacy ? 24 : 22,
                fontWeight: FontWeight.bold,
                color: headingColor,
              ),
            ),
            for (final paragraph in section.value)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(paragraph, style: bodyStyle),
              ),
          ],
        ],
      ),
    );
  }
}
