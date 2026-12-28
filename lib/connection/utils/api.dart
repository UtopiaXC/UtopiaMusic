class Api {
  static const String urlSiteBase = 'https://www.bilibili.com';
  static const String urlBase = 'https://api.bilibili.com';
  static const String urlLiveBase = 'https://api.live.bilibili.com';
  static const String urlLoginBase = 'https://passport.bilibili.com';
  static const String urlSearchBase = 'https://s.search.bilibili.com';
  static const String urlCommentBase = 'https://comment.bilibili.com';

  // Web login URL
  static const String urlWebLogin = 'https://passport.bilibili.com/login';
  static const List<String> webLoginSuccessUrls = [
    'https://www.bilibili.com',
    'https://m.bilibili.com',
    'https://passport.bilibili.com/ajax/miniLogin/redirect',
  ];

  static const String urlRecommentList =
      '/x/web-interface/wbi/index/top/feed/rcmd';
  static const String urlPopularList = '/x/web-interface/popular';
  static const String urlVideoPlay = '/x/player/playurl';
  static const String urlVideoReply = '/x/v2/reply';
  static const String urlVideoReplyReply = '/x/v2/reply/reply';
  static const String urlNav = '/x/web-interface/nav';
  static const String urlRanking = '/x/web-interface/ranking/v2';
  static const String urlRankingRegion = '/x/web-interface/ranking/region';
  static const String urlMusicComprehensiveRank =
      '/x/centralization/interface/music/comprehensive/web/rank';
  static const String urlNewMusic = '/x/centralization/interface/new/music';
  static const String urlNewMusicBanner =
      '/x/centralization/interface/new/music/banner';
  static const String urlRegionFeedRcmd = '/x/web-interface/region/feed/rcmd';
  static const String urlPlayUrlWbi = '/x/player/wbi/playurl';
  static const String urlPlayHistoryHeartbeat =
      '/x/click-interface/web/heartbeat';
  static const String urlSearch = '/x/web-interface/search/type';
  static const String urlSearchWbi = '/x/web-interface/wbi/search/type';
  static const String urlSearchSuggest = '/main/suggest';
  static const String urlVideoDetailWbi = '/x/web-interface/wbi/view';
  static const String urlVideoDetail = '/x/web-interface/view';
  static const String urlVideoPageList = '/x/player/pagelist';
  static const String urlArchiveRelated = '/x/web-interface/archive/related';
  static const String urlDynamicFeed = '/x/polymer/web-dynamic/v1/feed/all';
  static const String urlFavoriteFolderList = '/x/v3/fav/folder/list';
  static const String urlFavFolderCreatedListAll =
      '/x/v3/fav/folder/created/list-all';
  static const String urlFavFolderCreatedList = '/x/v3/fav/folder/created/list';
  static const String urlFavFolderCollectedList =
      '/x/v3/fav/folder/collected/list';
  static const String urlFavFolderInfo = '/x/v3/fav/folder/info';
  static const String urlFavFolderEdit = '/x/v3/fav/folder/edit';
  static const String urlFavoriteResourceList = '/x/v3/fav/resource/list';
  static const String urlCollectionResourceList = '/x/space/fav/season/list';
  static const String urlCreatedCollections =
      '/x/polymer/web-space/seasons_series_list';
  static const String urlLoginQRCodeGenerate =
      '/x/passport-login/web/qrcode/generate';
  static const String urlLoginQRCodePoll = '/x/passport-login/web/qrcode/poll';
  static const String urlUserInfo = '/x/space/wbi/acc/info';
  static const String passportTvBase = 'https://passport.bilibili.com';
  static const String urlTvLoginQRCodeAuthCode =
      '/x/passport-tv-login/qrcode/auth_code';
  static const String urlTvLoginQRCodePoll = '/x/passport-tv-login/qrcode/poll';
  static const String urlOauthInfo = '/x/passport-login/oauth2/info';
  static const String urlRefreshToken = '/x/passport-login/oauth2/refresh_token';
  static const String urlConfirmRefresh = '/x/passport-login/confirm/refresh';
  static const String tvAppKey = '4409e2ce8ffd12b8';
  static const String tvAppSecret = '59b43e04ad6965f34319062b478f83dd';
  static const String androidAppKey = 'dfca71928277209b';
  static const String androidAppSecret = 'b5475a8825547a4fc26c7d518eaaa02e';
  static const String urlExit = '/login/exit/v2';
  static const String urlUserCard = '/x/web-interface/card';
  static const String urlUserStat = '/x/space/upstat';
  static const String urlUserVideo = '/x/space/wbi/arc/search';
  static const String urlUserFollowings = '/x/relation/followings';
  static const String urlRelationModify = '/x/relation/modify';
  static const String urlArchiveLike = '/x/web-interface/archive/like';
  static const String urlArchiveCoin = '/x/web-interface/coin/add';
  static const String urlArchiveFav = '/x/v3/fav/resource/deal';
  static const String urlFavFolderAdd = '/x/v3/fav/folder/add';
  static const String urlFavFolderDel = '/x/v3/fav/folder/del';
  static const String urlHistoryCursor = '/x/web-interface/history/cursor';
  static const String urlBatchDel = '/x/v3/fav/resource/batch-del';
  static const String urlAiSubtitle = '/x/web-interface/view/conclusion/get';
  static const String urlDanmuku = '/video/av';
  static const String urlFingerSpi = '/x/frontend/finger/spi';
  static const String urlLiveFollowed = '/xlive/web-ucenter/user/following';
  static const String urlLiveIndexList =
      '/xlive/web-interface/v1/index/getList';
  static const String urlLiveRecommend =
      '/xlive/web-interface/v1/second/getListByArea';
  static const String urlAppBase = 'https://app.bilibili.com';
  static const String urlAppSpace = '/x/v2/space';
  static const String urlAppSpaceArchive = '/x/v2/space/archive/cursor';
  static const String urlAppRcmd = '/x/v2/feed/index';
  static const String urlExClimbWuzhi = '/x/internal/gaia-gateway/ExClimbWuzhi';

  static const String urlLiveRoomInfo = '/room/v1/Room/get_info';
  static const String urlLiveRoomByMid = '/room/v1/Room/getRoomInfoOld';
  static const String urlLivePlayInfo =
      '/xlive/web-room/v2/index/getRoomPlayInfo';
  static const String urlLivePlayUrl = '/room/v1/Room/playUrl';
  static const String urlLiveDanmuInfo =
      '/xlive/web-room/v1/index/getDanmuInfo';
  static const String urlLiveDanmuHistory = '/xlive/web-room/v1/dM/gethistory';
}
