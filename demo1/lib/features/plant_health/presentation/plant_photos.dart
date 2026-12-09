// រូបត្រូវនៅក្នុង assets/images/ (បានប្រកាសក្នុង pubspec.yaml រួចហើយ)
// បើឯកសារបាត់ ទំព័របង្ហាញប្រអប់បៃតងស្រាលជំនួស មិនបាក់
const Map<String, String> zonePhotoAssets = {
  'A': 'assets/images/zone_leafy_greens.png',
  'B': 'assets/images/zone_tomatoes.png',
  'C': 'assets/images/zone_herbs.png',
};

const String observationPhotoAsset = 'assets/images/plant_tomato_leaf.png';

String? zonePhoto(String zoneId) => zonePhotoAssets[zoneId];
