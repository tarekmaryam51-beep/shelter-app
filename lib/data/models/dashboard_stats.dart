class DashboardStats {
  const DashboardStats({
    required this.totalAnimals,
    required this.available,
    required this.pendingRequests,
    required this.newReports,
  });

  final int totalAnimals;
  final int available;
  final int pendingRequests;
  final int newReports;
}
