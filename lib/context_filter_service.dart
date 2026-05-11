// context_filter_service.dart
import 'dart:math';
import 'package:mira/services/openrouter_service.dart';
import 'package:collection/collection.dart';

class ContextFilterService {
  /// Filters relevant messages using embeddings and cosine similarity.
  /// Returns top-N most relevant messages based on semantic similarity.
  static Future<String> filterRelevantContext(
      List<String> sessionHistory, String currentQuery,
      {int topN = 5}) async {
    if (sessionHistory.isEmpty) return '';

    // Get embeddings for all past messages
    final pastEmbeddings = await Future.wait(
      sessionHistory.map((msg) => OpenRouterService.embed(msg)).toList(),
    );

    // Get embedding for the current user query
    final queryEmbedding = await OpenRouterService.embed(currentQuery);

    // Score similarity
    final scored = List.generate(sessionHistory.length, (i) {
      final sim = cosineSimilarity(queryEmbedding, pastEmbeddings[i]);
      return {'message': sessionHistory[i], 'score': sim};
    });

    // Take top N most similar messages
    final top = scored.sorted((a, b) => b['score'].compareTo(a['score'])).take(topN);
    return top.map((e) => e['message']).join('\n');
  }

  static double cosineSimilarity(List<double> a, List<double> b) {
    final dotProduct = a.asMap().entries.map((e) => e.value * b[e.key]).sum;
    final normA = sqrt(a.map((v) => v * v).sum);
    final normB = sqrt(b.map((v) => v * v).sum);
    return dotProduct / (normA * normB);
  }
}

