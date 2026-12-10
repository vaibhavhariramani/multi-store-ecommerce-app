class CustomMutations {
  // static String createUserByEmails({
  //   required Map<String, dynamic> payload,
  // }) =>
  //     """mutation MyMutation {
  //             createUsers(input: {fullname: "${payload['fullname']}", email: "${payload['email']}", phn_number:"${payload['phn_number']}", phonepinID: "${payload['phoneCode']}", user_type: CUSTOMER}) {
  //               email
  //               fullname
  //               phn_number
  //               phonepinID
  //               id
  //             }
  //           }""";

  static String createAndUpdateUserByEmail =
      """mutation MyMutation(\$fullname: String, \$email: AWSEmail, \$phn_number: AWSPhone) {
    createUsers(input: {fullname: \$fullname, email: \$email, phn_number: \$phn_number, user_type: CUSTOMER}) {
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
  }
  """;

  // static String createUserByGmail =
  //     """mutation MyMutation(\$fullname: String, \$email: AWSEmail, \$gmail_id: AWSEmail, \$phn_number: AWSPhone) {
  //       createUsers(input: {fullname: \$fullname, email: \$email, gmail_id: \$gmail_id, phn_number: \$phn_number, user_type: CUSTOMER}) {
  //         email
  //         gmail_id
  //         applie_id
  //         fb_id
  //         fullname
  //         phn_number
  //         phonepinID
  //         user_type
  //         id
  //       }
  //     }""";
  static String createAndUpdateUserByGmailId =
      """mutation MyMutation(\$fullname: String, \$email: AWSEmail, \$phn_number: AWSPhone) {
        createUsers(input: {fullname: \$fullname, email: \$email, phn_number: \$phn_number, user_type: CUSTOMER}) {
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
      }""";

  static String createAndUpdateuserByFacebookId =
      """mutation MyMutation(\$fullname: String, \$email: AWSEmail, \$fb_id: AWSEmail, \$phn_number: AWSPhone) {
    createUsers(input: {fullname: \$fullname, email: \$email, fb_id: \$fb_id, phn_number: \$phn_number, user_type: CUSTOMER}) {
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
  }
  """;

  static String createAndUpdateUserByAppleId =
      """mutation MyMutation(\$fullname: String, \$email: AWSEmail, \$applie_id: AWSEmail, \$phn_number: AWSPhone) {
    createUsers(input: {fullname: \$fullname, email: \$email, applie_id: \$applie_id, phn_number: \$phn_number, user_type: CUSTOMER}) {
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
  }
  """;

  static String addFavorite =
      """mutation MyMutation(\$id: ID, \$shopID: ID, \$usersID: ID) {
    createUserShopFavourite(input: {id: \$id, shopID: \$shopID, usersID: \$usersID}) {
      id
      shopID
      updatedAt
      usersID
      _deleted
      _version
    }
  }""";

  static String removeFavorite = """mutation MyMutation(\$id: ID = "") {
    deleteUserShopFavourite(input: {id: \$id, _version: 1}) {
      id
      shopID
      updatedAt
      usersID
      _deleted
      _version
    }
  }""";

  static String updateUserData =
      """mutation MyMutation(id: ID, fullname: String, img_token: String ) {
    updateUsers(input: {id: \$id, fullname: \$fullname, img_token: \$img_token}) {
      id
      fullname
      img_token
    }
  }""";
}
