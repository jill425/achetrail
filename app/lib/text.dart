import 'diary/entry.dart';
import 'diary/moh.dart';

const appTitle = 'AcheTrail';
const addEntryTitle = '記錄頭痛';
const saveLabel = '儲存';
const dayLabel = '日期';
const intensityLabel = '強度';
const medicinesLabel = '今天吃的止痛藥';
const noEntries = '還沒有紀錄。按右下角開始記錄。';
const notMedicalAdvice = '本 App 僅供記錄，不提供醫療建議。';

String headacheDaysText(int days) => '本月頭痛 $days 天';
String medicineDaysText(int days) => '本月吃止痛藥 $days 天';
String intensityText(int value) => '強度 $value／10';

const medicineNames = {
  MedicineClass.simpleAnalgesic: '一般止痛藥（普拿疼、布洛芬等）',
  MedicineClass.triptan: '翠普登類',
  MedicineClass.ergot: '麥角類',
  MedicineClass.opioid: '鴉片類',
  MedicineClass.combination: '複方止痛藥',
};

const mohMessages = {
  MohLevel.belowThreshold: '',
  MohLevel.nearThreshold: '本月吃止痛藥的天數接近常見的參考上限，可以留意。',
  MohLevel.overThreshold: '本月吃止痛藥的天數已超過常見的參考上限。下次回診時，可以帶這份紀錄和醫師討論。',
};
