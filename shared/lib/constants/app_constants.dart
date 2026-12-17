class FirestoreCollections {
  static const String users = 'users';
  static const String products = 'products';
  static const String categories = 'categories';
  static const String orders = 'orders';
  static const String serviceRequests = 'service_requests';
  static const String payments = 'payments';
  static const String notifications = 'notifications';
  static const String settings = 'settings';
}

class UserRoles {
  static const String customer = 'customer';
  static const String dealer = 'dealer';
  static const String admin = 'admin';
}

class DealerApprovalStatus {
  static const String pending = 'pending';
  static const String approved = 'approved';
  static const String rejected = 'rejected';
}

class OrderStatus {
  static const String placed = 'placed';
  static const String confirmed = 'confirmed';
  static const String processing = 'processing';
  static const String shipped = 'shipped';
  static const String outForDelivery = 'out_for_delivery';
  static const String delivered = 'delivered';
  static const String cancelled = 'cancelled';

  static const List<String> all = [
    placed,
    confirmed,
    processing,
    shipped,
    outForDelivery,
    delivered,
    cancelled,
  ];

  static String label(String status) {
    switch (status) {
      case placed:
        return 'Placed';
      case confirmed:
        return 'Confirmed';
      case processing:
        return 'Processing';
      case shipped:
        return 'Shipped';
      case outForDelivery:
        return 'Out for Delivery';
      case delivered:
        return 'Delivered';
      case cancelled:
        return 'Cancelled';
      default:
        return status;
    }
  }
}

class ServiceStatus {
  static const String requested = 'requested';
  static const String assigned = 'assigned';
  static const String inProgress = 'in_progress';
  static const String completed = 'completed';
  static const String cancelled = 'cancelled';

  static const List<String> all = [
    requested,
    assigned,
    inProgress,
    completed,
    cancelled,
  ];

  static String label(String status) {
    switch (status) {
      case requested:
        return 'Requested';
      case assigned:
        return 'Assigned';
      case inProgress:
        return 'In Progress';
      case completed:
        return 'Completed';
      case cancelled:
        return 'Cancelled';
      default:
        return status;
    }
  }
}

class ServiceTypes {
  static const String installation = 'Installation';
  static const String amc = 'AMC (Annual Maintenance)';
  static const String filterReplacement = 'Filter Replacement';
  static const String repair = 'Repair & Troubleshooting';
  static const String waterQualityTest = 'Water TDS Quality Test';

  static const List<String> all = [
    installation,
    amc,
    filterReplacement,
    repair,
    waterQualityTest,
  ];
}

class PaymentStatus {
  static const String pending = 'pending';
  static const String success = 'success';
  static const String failed = 'failed';
  static const String refunded = 'refunded';
}

class AppConstants {
  static const String appName = 'AquaPure';
  static const String currencySymbol = '₹';
  static const double gstRate = 0.18;
  static const double freeShippingThreshold = 2000.0;
  static const double standardShippingFee = 149.0;
  static const int dealerMinBulkQty = 3;
}

