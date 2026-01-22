import '../models/history_model.dart';

List<HistoryModel> historyList = [];
class HistoryModel {
  final int nailIndex; // WAJIB INT
  final DateTime createdAt;

  HistoryModel({
    required this.nailIndex,
    required this.createdAt,
  });
}
