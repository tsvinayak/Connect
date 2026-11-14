import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';

class CallsQueueScreen extends StatelessWidget {
  final AppState state;

  const CallsQueueScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final doctors = state.doctors.where((d) => !d.dnc).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Doctor call queue',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: doctors.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: AppTheme.divider),
                  itemBuilder: (context, i) {
                    final d = doctors[i];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 4),
                      title: Text(d.name,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700)),
                      subtitle: Text('${d.specialty} · ${d.due}',
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textMuted)),
                      trailing: TextButton(
                        onPressed: () {
                          state.selectDoctor(d);
                          state.startCall();
                        },
                        child: const Text('Prepare →',
                            style: TextStyle(
                                color: AppTheme.primary,
                                fontWeight: FontWeight.w700)),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}
