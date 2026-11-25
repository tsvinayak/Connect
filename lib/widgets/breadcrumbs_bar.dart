import 'package:flutter/material.dart';
import '../models/doctor.dart';
import '../models/job.dart';
import '../theme/app_theme.dart';

class BreadcrumbsBar extends StatelessWidget {
  final Doctor? doctor;
  final Job? job;
  final bool isInCall;
  final VoidCallback onHome;
  final VoidCallback? onDoctor;

  const BreadcrumbsBar({
    super.key,
    this.doctor,
    this.job,
    required this.isInCall,
    required this.onHome,
    this.onDoctor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          // Clear back navigation affordance
          InkWell(
            onTap: onHome,
            borderRadius: BorderRadius.circular(4),
            child: const Padding(
              padding: EdgeInsets.only(right: 4, top: 2, bottom: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.arrow_back, size: 14, color: AppTheme.primary),
                  SizedBox(width: 4),
                  Text(
                    'Candidates',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (doctor != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Text('/',
                  style: TextStyle(color: Color(0xFFA4B5AD), fontSize: 12)),
            ),
            if (job != null || isInCall) ...[
              GestureDetector(
                onTap: onDoctor,
                child: Text(
                  doctor!.name,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text('/',
                    style: TextStyle(color: Color(0xFFA4B5AD), fontSize: 12)),
              ),
              Expanded(
                child: Text(
                  isInCall ? 'Call Workspace' : job!.title,
                  style:
                      const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ] else ...[
              Expanded(
                child: Text(
                  doctor!.name,
                  style:
                      const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
