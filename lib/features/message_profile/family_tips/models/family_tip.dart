class FamilyTip {
  const FamilyTip({
    required this.heroTitle,
    required this.category,
    required this.title,
    required this.summary,
    required this.readTime,
    required this.date,
    required this.steps,
    required this.relatedArticles,
  });

  final String heroTitle;
  final String category;
  final String title;
  final String summary;
  final String readTime;
  final String date;
  final List<String> steps;
  final List<RelatedArticle> relatedArticles;
}

class RelatedArticle {
  const RelatedArticle({
    required this.highlight,
    required this.title,
  });

  final String highlight;
  final String title;
}


