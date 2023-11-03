class CustomQueries {
  static String getAvailableCountryList = """query MyQuery {
    syncPhonePins {
      items {
        abbr
        country_name
        id
        pin
      }
    }
  }""";

  static String getUserbyEmail = """query MyQuery(\$email: String) {
    listUsers(filter: {email: {eq: \$email}}, limit: 1000) {
      items {
        _deleted
        email
        gmail_id
        applie_id
        fb_id
        fullname
        phn_number
        phonepinID
        user_type
        id
      }
      nextToken
    }
  }""";

  static String getUserbyEmailwithToken =
      """query MyQuery(\$email: String, \$nextToken: String) {
    listUsers(filter: {email: {eq: \$email}}, limit: 1000, nextToken: \$nextToken) {
      items {
        _deleted
        email
        gmail_id
        applie_id
        fb_id
        fullname
        phn_number
        phonepinID
        user_type
        id
      }
      nextToken
    }
  }""";

  static String getUserbyID = """query MyQuery(\$id: ID = "") {
    getUsers(id: \$id) {
      _deleted
      email
      img_token
      gmail_id
      applie_id
      fb_id
      fullname
      phn_number
      phonepinID
      user_type
      id
    }
  }""";

  // static String getUserbyAppleId =
  //     """query MyQuery(\$email: String, \$appleEmail: String) {
  //   listUsers(filter: {email: {eq: \$email}, or: {applie_id: {eq: \$appleEmail}}}) {
  //     items {
  //       _deleted
  //       email
  //       gmail_id
  //       applie_id
  //       fb_id
  //       fullname
  //       phn_number
  //       phonepinID
  //       user_type
  //       id
  //     }
  //   }
  // }""";

  // static String getUserbyFacebookId =
  //     """query MyQuery(\$email: String, \$facebookEmail: String) {
  //   listUsers(filter: {email: {eq: \$email}, or: {fb_id: {eq: \$facebookEmail}}}) {
  //     items {
  //       _deleted
  //       email
  //       gmail_id
  //       applie_id
  //       fb_id
  //       fullname
  //       phn_number
  //       phonepinID
  //       user_type
  //       id
  //     }
  //   }
  // }""";

  // static String getUserbyGoogleId = """query MyQuery( \$email: String) {
  //   listUsers(filter: {gmail_id: {eq: \$email}}) {
  //     items {
  //       _deleted
  //       email
  //       gmail_id
  //       applie_id
  //       fb_id
  //       fullname
  //       phn_number
  //       phonepinID
  //       user_type
  //       id
  //     }
  //   }
  // }""";

  static String shopCategoriesQuery = """query MyQuery {
    syncShopCategories {
      items {
        category_name
        id
        image_token
        _deleted
      }
    }
  } """;

  static String shopListQuery = """query MyQuery {
    syncShops {
      items {
        id
        img_token
        lat
        lon
        name
        rating
        opening_time
        phn_number
        phy_address
        shopcategoryID
        usersID
        closing_time
        about
        _deleted
      }
    }
  }""";

  static String offerMagazineListQuery = """query MyQuery {
    syncMagazines {
      items {
        img_tokens
        id
        offer_ends_on
        thumbnail
        title
        website_url
        _deleted
      }
    }
  }""";

  static String productListQuery = """query MyQuery {
    syncProducts {
      items {
        available_from
        created_on
        currency_type
        deal_type
        discount
        expires_on
        has_offer
        id
        img_token
        is_available
        name
        offer_description
        offer_title
        price
        product_category
        product_description
        shopID
        _deleted
      }
    }
  }""";

  static String shopListByCategoryIDQuery = """query MyQuery(\$categoryID: ID) {
    syncShops(filter: {shopcategoryID: {eq: \$categoryID}}) {
      items {
        id
        img_token
        lat
        lon
        name
        rating
        opening_time
        phn_number
        phy_address
        shopcategoryID
        usersID
        closing_time
        about
        _deleted
      }
    }
  }""";

  static String shopByIdQuery = """query MyQuery(\$shopID: ID = "") {
    syncShops(filter: {id: {eq: \$shopID}}) {
      items {
        id
        img_token
        lat
        lon
        rating
        name
        opening_time
        phn_number
        phy_address
        shopcategoryID
        usersID
        closing_time
        about
        _deleted
      }
    }
  }""";

  static String getAllFavoriteShops = """query MyQuery(\$userID: ID = "") {
    syncUserShopFavourites(filter: {usersID: {eq: \$userID}}) {
      items {
        id
        shopID
        updatedAt
        usersID
        _deleted
        _version
      }
    }
  }""";

  static String shopProductsList = """query MyQuery(\$id: ID = "") {
    syncProducts(filter: {shopID: {eq: \$id}}) {
      items {
        deal_type
        discount
        has_offer
        currency_type
        id
        img_token
        is_available
        available_from
        expires_on
        name
        offer_description
        offer_title
        price
        product_category
        product_description
        shopID
        _deleted
      }
    }
  }""";
//   static String shopProductsListfiltered = """query MyQuery {
//   searchProducts(filter: {shopID: {eq: \$id}, available_from: {lte: "2022-03-08T13:36:08.072Z"}, expires_on: {gte: "2022-03-08T13:36:08.072Z"}}, sort: {direction: desc, field: created_on}) {
//     items {
//       deal_type
//         discount
//         has_offer
//         currency_type
//         id
//         img_token
//         is_available
//         available_from
//         expires_on
//         name
//         offer_description
//         offer_title
//         price
//         product_category
//         product_description
//         shopID
//         _deleted
//     }
//   }
// }""";
  static String shopProductsListfiltered =
      """query MyQuery(\$id: ID = "",\$time: ID = "") {
    searchProducts(
      filter: {
        shopID: {eq: \$id},
        available_from: {lte: "\$time"}, 
        expires_on: {gte: "\$time"}, 
        is_published: {ne: false}, 
        sort: {direction: desc, field: created_on}
      }
    ) {
      items {
        updatedAt
        start_date
        sku
        shopID
        product_description
        product_category
        price
        offer_title
        offer_description
        name
        is_published
        is_available
        img_token
        id
        has_offer
        expires_on
        discount
        deal_type
        currency_type
        created_on
        createdAt
        available_from
        _lastChangedAt
        _deleted
        _version
      }
    }
  }""";
}
