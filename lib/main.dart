import 'package:book/core/config/app_route.dart';
import 'package:book/core/service/storage_initialization_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://celxlkqqzqovxuapycli.supabase.co',
    anonKey: 'sb_publishable_GwQvPqulARy5OHaQXz4zIw_tNTpI6OZ',
  );

  // Initialize storage buckets
  await StorageInitializationService.initializeStorageBuckets();

  runApp(const BookBuyApp());
}
