class WorkspaceTimezoneOption {
  const WorkspaceTimezoneOption(this.iana, this.labelEn, this.labelAr);

  final String iana;
  final String labelEn;
  final String labelAr;
}

const workspaceTimezoneOptions = <WorkspaceTimezoneOption>[
  WorkspaceTimezoneOption(
    'Africa/Cairo',
    'Egypt — Cairo (UTC+2)',
    'مصر — القاهرة (UTC+2)',
  ),
  WorkspaceTimezoneOption(
    'Asia/Riyadh',
    'Saudi Arabia — Riyadh (UTC+3)',
    'السعودية — الرياض (UTC+3)',
  ),
  WorkspaceTimezoneOption(
    'Asia/Dubai',
    'UAE — Dubai (UTC+4)',
    'الإمارات — دبي (UTC+4)',
  ),
  WorkspaceTimezoneOption('Asia/Kuwait', 'Kuwait (UTC+3)', 'الكويت (UTC+3)'),
  WorkspaceTimezoneOption(
    'Asia/Qatar',
    'Qatar — Doha (UTC+3)',
    'قطر — الدوحة (UTC+3)',
  ),
  WorkspaceTimezoneOption(
    'Asia/Bahrain',
    'Bahrain — Manama (UTC+3)',
    'البحرين — المنامة (UTC+3)',
  ),
  WorkspaceTimezoneOption(
    'Asia/Muscat',
    'Oman — Muscat (UTC+4)',
    'عُمان — مسقط (UTC+4)',
  ),
  WorkspaceTimezoneOption(
    'Asia/Amman',
    'Jordan — Amman (UTC+3)',
    'الأردن — عمّان (UTC+3)',
  ),
  WorkspaceTimezoneOption(
    'Asia/Baghdad',
    'Iraq — Baghdad (UTC+3)',
    'العراق — بغداد (UTC+3)',
  ),
  WorkspaceTimezoneOption(
    'Asia/Beirut',
    'Lebanon — Beirut (UTC+2)',
    'لبنان — بيروت (UTC+2)',
  ),
  WorkspaceTimezoneOption(
    'Africa/Casablanca',
    'Morocco — Casablanca (UTC+1)',
    'المغرب — الدار البيضاء (UTC+1)',
  ),
  WorkspaceTimezoneOption(
    'Africa/Tunis',
    'Tunisia — Tunis (UTC+1)',
    'تونس (UTC+1)',
  ),
  WorkspaceTimezoneOption(
    'Europe/Istanbul',
    'Turkey — Istanbul (UTC+3)',
    'تركيا — إسطنبول (UTC+3)',
  ),
  WorkspaceTimezoneOption(
    'Europe/London',
    'UK — London (UTC+0)',
    'المملكة المتحدة — لندن (UTC+0)',
  ),
  WorkspaceTimezoneOption(
    'Europe/Paris',
    'France — Paris (UTC+1)',
    'فرنسا — باريس (UTC+1)',
  ),
  WorkspaceTimezoneOption(
    'America/New_York',
    'US — New York (UTC-5)',
    'الولايات المتحدة — نيويورك (UTC-5)',
  ),
  WorkspaceTimezoneOption('UTC', 'UTC (UTC+0)', 'التوقيت العالمي (UTC+0)'),
];

List<WorkspaceTimezoneOption> buildTimezoneOptionsWithDetected(
  String selectedIana,
) {
  final exists = workspaceTimezoneOptions.any((o) => o.iana == selectedIana);
  if (exists) return workspaceTimezoneOptions;
  return [
    WorkspaceTimezoneOption(selectedIana, selectedIana, selectedIana),
    ...workspaceTimezoneOptions,
  ];
}
