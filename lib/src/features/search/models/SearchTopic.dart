enum SearchTopic {
  all(null),
  romance('romance'),
  mystery('mystery'),
  adventure('adventure'),
  fantasy('fantasy');

  const SearchTopic(this.value);

  final String? value;
}
