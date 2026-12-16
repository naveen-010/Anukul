/// Self-reported context, never an official classification or coaching rule.
/// IPC classification overview checked 2026-09-20.
const impairmentGroups = <String, String>{
  'muscle_power': 'Impaired muscle power',
  'passive_range': 'Impaired passive range of movement',
  'limb_difference': 'Limb deficiency and/or limb length difference',
  'short_stature': 'Short stature',
  'coordination': 'Coordination impairments',
  'vision': 'Vision impairment',
  'intellectual': 'Intellectual impairment',
};

const badmintonClasses = <String, String>{
  'WH1': 'Wheelchair 1',
  'WH2': 'Wheelchair 2',
  'SL3': 'Standing · lower limb 3',
  'SL4': 'Standing · lower limb 4',
  'SU5': 'Standing · upper limb 5',
  'SH6': 'Short stature 6',
};

class AthleteClassification {
  const AthleteClassification(
      {this.impairments = const [], this.badmintonClass});
  final List<String> impairments;
  final String? badmintonClass;

  Map<String, dynamic> toJson() => {
        'impairments': impairments,
        'badmintonClass': badmintonClass,
      };

  factory AthleteClassification.fromJson(Map<String, dynamic> json) =>
      AthleteClassification(
        impairments: List.unmodifiable((json['impairments'] as List? ?? [])
            .whereType<String>()
            .where(impairmentGroups.containsKey)
            .toSet()),
        badmintonClass: badmintonClasses.containsKey(json['badmintonClass'])
            ? json['badmintonClass'] as String
            : null,
      );
}
