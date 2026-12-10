class CustomSubscriptions {
  static String onFavoriteCreateSubscription = """subscription MySubscription {
    onCreateUserShopFavourite {
      id
      shopID
      updatedAt
      usersID
      _deleted
    }
  }""";

  static String onFavoriteDeleteSubscription = """subscription MySubscription {
    onDeleteUserShopFavourite {
      id
      shopID
      updatedAt
      usersID
      _deleted
    }
  }""";
}
