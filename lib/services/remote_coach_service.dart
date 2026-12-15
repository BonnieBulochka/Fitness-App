import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;
import 'package:image/image.dart' as img;

import '../backend/backend.dart';
import '../data/providers.dart' show dayKey, exerciseById;
import '../models/coach.dart';
import '../models/food.dart';
import '../models/progress.dart';
import 'coach_service.dart';

/// The real AI coach: the `coach` server function, which sends this user's
/// data (and, for an assessment, the newest and previous photo sets) to the
/// AI provider. See supabase/functions/coach/index.ts.
class RemoteCoachService implements CoachService {
  RemoteCoachService(this._backend);
  final Backend _backend;

  /// Everything the coach reasons from, compact. No photos here.
  static Map<String, dynamic> payload(CoachContext c) {
    String d(DateTime x) => dayKey(x);
    final since = c.now.subtract(const Duration(days: 56));
    final cardioSince = c.now.subtract(const Duration(days: 28));
    final cycleTracked = c.checkIns.any((x) => x.cyclePhase != null && x.cyclePhase != 'Not tracking');
    return {
      'name': c.name,
      'today': d(c.now),
      'profile': c.profile?.toJson(),
      'menstrualCycleTracked': cycleTracked,
      'targets': c.goals.toJson(),
      'activityGoals': c.activityGoals.toJson(),
      'checkIns': [
        for (final x in c.checkIns)
          {...x.toJson()..remove('photos'), 'photosTaken': x.photos.keys.map((p) => p.name).toList()},
      ],
      'foodLog14Days': [
        for (final e in c.foodHistory.isEmpty ? c.diary : c.foodHistory)
          {
            'date': d(e.date),
            'meal': e.mealId,
            'food': e.foodName,
            'amount': e.quantity.isNotEmpty ? e.quantity : '${e.grams.round()} g',
            'kcal': e.macros.kcal.round(),
            'protein': e.macros.protein.round(),
            'carbs': e.macros.carbs.round(),
            'fat': e.macros.fat.round(),
          },
      ],
      'mealsTickedOffThisWeek': c.mealsCompleted,
      'workouts8Weeks': [
        for (final w in c.workouts.where((w) => !w.date.isBefore(since)))
          {
            'date': d(w.date),
            'routine': w.routineName,
            'minutes': w.durationMinutes,
            'gym': ?w.gymName,
            'sets': [
              for (final s in w.sets)
                {
                  'exercise': _exerciseName(s.exerciseId),
                  'reps': s.reps,
                  'kg': ?s.weightKg,
                  'seconds': ?s.durationSeconds,
                },
            ],
          },
      ],
      'personalRecordsThisWeek': c.recordsThisWeek.map((r) => r.message).toList(),
      'cardio4Weeks': [
        for (final s in c.cardio.where((s) => !s.date.isBefore(cardioSince)))
          {
            'date': d(s.date),
            'type': s.type.name,
            'minutes': s.minutes,
            'kcal': s.kcal.round(),
            'avgHeartRate': ?s.avgHeartRate,
            if (s.notes.isNotEmpty) 'notes': s.notes,
          },
      ],
      'stepsLast7Days': c.steps,
      'waterMlLast7Days': c.waterMl,
      'previousAssessments': c.previousAssessments.length > 3
          ? c.previousAssessments.sublist(c.previousAssessments.length - 3)
          : c.previousAssessments,
    };
  }

  static String _exerciseName(String id) {
    try {
      return exerciseById(id).name;
    } catch (_) {
      return id;
    }
  }

  /// The newest check-in with photos and the one before it with photos.
  static Future<List<Map<String, String>>> photos(List<CheckIn> checkIns) async {
    final withPhotos = checkIns.where((c) => c.photos.isNotEmpty).toList();
    final latest = withPhotos.isEmpty ? null : withPhotos.last;
    final previous = withPhotos.length < 2 ? null : withPhotos[withPhotos.length - 2];
    final out = <Map<String, String>>[];
    for (final (stage, c) in [('previous', previous), ('latest', latest)]) {
      if (c == null) continue;
      for (final pose in PhotoPose.values) {
        final path = c.photos[pose];
        if (path == null) continue;
        final file = File(path);
        if (!file.existsSync()) continue;
        final small = await compute(_shrink, await file.readAsBytes());
        if (small == null) continue;
        out.add({'when': stage, 'pose': pose.name, 'dataUrl': 'data:image/jpeg;base64,${base64Encode(small)}'});
      }
    }
    return out;
  }

  /// 1024 px on the long side, JPEG: enough to judge shape and definition.
  static List<int>? _shrink(List<int> bytes) {
    final image = img.decodeImage(Uint8List.fromList(bytes));
    if (image == null) return null;
    final resized = image.width >= image.height
        ? img.copyResize(image, width: image.width > 1024 ? 1024 : image.width)
        : img.copyResize(image, height: image.height > 1024 ? 1024 : image.height);
    return img.encodeJpg(resized, quality: 80);
  }

  @override
  Future<WeeklyReview> weeklyReview(CoachContext context) async {
    final r = await _backend.callFunction('coach', {
      'mode': 'review',
      'data': payload(context),
      'photos': await photos(context.checkIns),
    });
    final text = (r['text'] as String? ?? '').trim();
    if (text.isEmpty) throw const BackendException('The AI coach sent an empty answer. Please try again.');
    final g = r['proposedGoals'];
    MacroGoals? goals;
    if (g is Map && g['kcal'] is num) {
      goals = MacroGoals(
        kcal: (g['kcal'] as num).toDouble(),
        protein: (g['protein'] as num? ?? context.goals.protein).toDouble(),
        carbs: (g['carbs'] as num? ?? context.goals.carbs).toDouble(),
        fat: (g['fat'] as num? ?? context.goals.fat).toDouble(),
      );
    }
    return WeeklyReview(text, proposedGoals: goals);
  }

  @override
  Future<String> chat(CoachContext context, List<CoachMessage> history, String message) async {
    final r = await _backend.callFunction('coach', {
      'mode': 'chat',
      'data': payload(context),
      'history': [
        for (final m in history.length > 20 ? history.sublist(history.length - 20) : history)
          {'fromUser': m.fromUser, 'text': m.text},
      ],
      'message': message,
    });
    final text = (r['text'] as String? ?? '').trim();
    if (text.isEmpty) throw const BackendException('The AI coach sent an empty answer. Please try again.');
    return text;
  }
}
