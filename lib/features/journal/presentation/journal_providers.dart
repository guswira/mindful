import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/journal_repository.dart';

/// How long a signed photo URL is reused — under its one-hour validity.
const journalPhotoUrlReuse = Duration(minutes: 50);

/// A signed URL for the private Supabase Storage photo at [path], valid for
/// an hour.
///
/// Kept for [journalPhotoUrlReuse] after its last listener goes: a list
/// row scrolling out and back in would otherwise sign a new URL, and a new
/// URL means a new download + decode of the same photo.
///
/// Hand-written rather than @riverpod: riverpod_generator's analyzer 7
/// crashes on the current SDK's syntax (see SPEC.md Stack decisions).
final journalPhotoUrlProvider = FutureProvider.autoDispose
    .family<String, String>(_journalPhotoUrl);

Future<String> _journalPhotoUrl(Ref ref, String path) async {
  final link = ref.keepAlive();
  final expiry = Timer(journalPhotoUrlReuse, link.close);
  ref.onDispose(expiry.cancel);
  final repository = await ref.watch(journalRepositoryProvider.future);
  return repository.signedPhotoUrl(path);
}
