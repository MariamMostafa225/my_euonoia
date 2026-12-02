import 'package:flutter/material.dart';

import '../data/eunoia_store.dart';
import '../theme/app_theme.dart';

class SafetyScreen extends StatefulWidget {
  const SafetyScreen({super.key});
  @override
  State<SafetyScreen> createState() => _SafetyScreenState();
}

class _SafetyScreenState extends State<SafetyScreen> {
  final store = EunoiaStore.instance;
  final fields = const {
    'warning': ('علامات الإنذار', 'إيه العلامات اللي بتظهر عليك وقت الضغط؟'),
    'people': (
      'أشخاص موثوق فيهم',
      'اسم الشخص، صلتك بيه، ورقم التواصل أو البديل.',
    ),
    'help': ('طريقة طلب المساعدة', 'مكالمة، رسالة، أو طلب مساعدة من شخص قريب؟'),
    'safePlaces': ('أماكن آمنة', 'فين تقدر تروح لو احتجت تبعد عن موقف ضاغط؟'),
    'emergencyPlan': (
      'التصرف وقت الخطر',
      'مين هتتواصل معاه؟ خدمة طوارئ أو قسم طوارئ؟',
    ),
    'emergency': (
      'معلومات مهمة للطوارئ',
      'رقم الطوارئ المحلي أو معلومات صحية مهمة (اختياري).',
    ),
  };
  late final Map<String, TextEditingController> controllers = {
    for (final e in fields.entries)
      e.key: TextEditingController(text: store.safety[e.key] ?? ''),
  };

  @override
  void initState() {
    super.initState();
    store.addListener(_onStoreChanged);
  }

  void _onStoreChanged() {
    for (final entry in store.safety.entries) {
      final controller = controllers[entry.key];
      if (controller != null && controller.text.trim().isEmpty) {
        controller.text = entry.value;
      }
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    store.removeListener(_onStoreChanged);
    for (final controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: EdgeInsets.all(14),
        children: [
          Text(
            'اكتب خطواتك وقت الضغط',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.gold,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'اكتب خطوات عملية ترجع لها. تقدر تعدلها في أي وقت.',
            textAlign: TextAlign.right,
            style: TextStyle(color: AppColors.muted),
          ),
          SizedBox(height: 14),
          Container(
            padding: EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.darkMode
                  ? const Color(0xFF392F2B)
                  : const Color(0xFFF3E8E4),
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'لو في خطر فوري، أو مش قادر تحافظ على سلامتك، اتصل بالطوارئ المحلية أو توجه لأقرب قسم طوارئ وخلي شخص موثوق معاك. يونويا مش خدمة طوارئ.',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: AppColors.darkMode
                    ? const Color(0xFFF3D9D1)
                    : const Color(0xFF573F38),
              ),
            ),
          ),
          SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 900
                  ? 3
                  : constraints.maxWidth >= 600
                      ? 2
                      : 1;
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface2,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        GridView.count(
                          crossAxisCount: columns,
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: columns == 1 ? 2.5 : 1.7,
                          children: [
                            for (final f in fields.entries)
                              TextField(
                                controller: controllers[f.key],
                                maxLines: 3,
                                minLines: 2,
                                textAlign: TextAlign.right,
                                textDirection: TextDirection.rtl,
                                decoration: InputDecoration(
                                  labelText: f.value.$1,
                                  hintText: f.value.$2,
                                  alignLabelWithHint: true,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: 18),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton(
                            onPressed: () async {
                              for (final e in controllers.entries) {
                                store.safety[e.key] = e.value.text.trim();
                              }
                              await store.save();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('خطة الأمان اتحفظت.')),
                                );
                              }
                            },
                            child: Text('احفظ الخطة'),
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'خطة الأمان محفوظة على هذا الجهاز فقط، وليست خدمة طوارئ.',
                          textAlign: TextAlign.right,
                          style:
                              TextStyle(color: AppColors.muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      );
}
