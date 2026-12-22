import 'package:flutter/material.dart';

import '../domain/support_repository.dart';
import 'support_detail_state.dart';

class SupportDetailScreen extends StatefulWidget {
  const SupportDetailScreen({
    required this.repository,
    required this.id,
    super.key,
  });
  final SupportRepository repository;
  final String id;
  @override
  State<SupportDetailScreen> createState() => SupportDetailScreenState();
}
