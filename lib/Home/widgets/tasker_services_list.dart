import 'package:flutter/material.dart';
import 'package:latache/Home/model/currency.dart';
import 'package:latache/Home/model/tasker_service.dart';
import 'package:latache/Utils/app_fonts.dart';
import 'package:latache/Utils/app_surfaces.dart';
import 'package:latache/Utils/colors.dart';
import 'package:latache/l10n/app_localizations.dart';

/// "6 yrs experience" for a service, or null when the tasker never said.
String? serviceExperienceLabel(AppLocalizations text, TaskerService service) {
  final int? years = service.yearsOfExperience;
  if (years == null) return null;
  if (years == 0) return text.uiExperienceUnderYear;
  return text.uiExperienceYears(years);
}

/// The trades on a tasker's profile, one row each: what it is, how long they
/// have done it, and what they charge for it.
class TaskerServicesList extends StatelessWidget {
  const TaskerServicesList({
    super.key,
    required this.services,
    required this.currency,
  });

  final List<TaskerService> services;
  final Currency currency;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (int i = 0; i < services.length; i++) ...[
        if (i > 0) const Divider(height: 1, color: AppColor.fieldBorder),
        _ServiceRow(service: services[i], currency: currency),
      ],
    ],
  );
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({required this.service, required this.currency});

  final TaskerService service;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations text = AppLocalizations.of(context);
    final String? experience = serviceExperienceLabel(text, service);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: softTint(AppColor.primary, radius: 12, alpha: 0.08),
            child: Icon(service.icon, size: 19, color: AppColor.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.body(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColor.textPrimary,
                  ),
                ),
                if (experience != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    experience,
                    style: AppFonts.body(
                      fontSize: 12.5,
                      color: AppColor.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (service.hourlyRate > 0) ...[
            const SizedBox(width: 10),
            Text(
              text.uiRatePerHourShortValue(currency.format(service.hourlyRate)),
              style: AppFonts.body(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: AppColor.textPrimary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
