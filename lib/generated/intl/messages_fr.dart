// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a fr locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'fr';

  static String m0(count) => "Auteurs bloqués (${count})";

  static String m1(count) => "${count} règles synchronisées";

  static String m2(count) => "Tout lire (${count})";

  static String m3(count) => "${count} lectures";

  static String m4(count) => "${count}0k lectures";

  static String m5(title) =>
      "Aucun élément dans ${title}. Rendez-vous sur Bilibili pour en créer.";

  static String m6(title) => "Cloner \"${title}\" en playlist locale ?";

  static String m7(error) => "Échec du clonage : ${error}";

  static String m8(title) => "Retirer \"${title}\" de ce dossier de favoris ?";

  static String m9(title) =>
      "Voulez-vous vraiment supprimer la playlist \"${title}\" ?";

  static String m10(category) => "Couleur - ${category}";

  static String m11(category) => "Ignorer : ${category}";

  static String m12(category) => "Voter et modifier - ${category}";

  static String m13(count) => "${count} ajoutés à la file de téléchargement";

  static String m14(count) => "Télécharger les ${count} éléments ?";

  static String m15(selected, total) => "Parties (${selected}/${total})";

  static String m16(count) => "Télécharger (${count})";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "collection_replace_ordered": MessageLookupByLibrary.simpleMessage(
      "Remplacer la file dans l\'ordre",
    ),
    "collection_replaced_ordered": MessageLookupByLibrary.simpleMessage(
      "File remplacée dans l\'ordre avec boucle",
    ),
    "collection_save_local_parts": MessageLookupByLibrary.simpleMessage(
      "Enregistrer",
    ),
    "collection_saved_locally": MessageLookupByLibrary.simpleMessage(
      "Collection enregistrée localement",
    ),
    "collection_update_local_parts": MessageLookupByLibrary.simpleMessage(
      "Mettre à jour",
    ),
    "common_add": MessageLookupByLibrary.simpleMessage("Ajouter"),
    "common_ai_subtitle": MessageLookupByLibrary.simpleMessage(
      "AI/Sous-titres",
    ),
    "common_alert": MessageLookupByLibrary.simpleMessage("Alerte"),
    "common_at_bottom": MessageLookupByLibrary.simpleMessage("Fin de la liste"),
    "common_audio_quality": MessageLookupByLibrary.simpleMessage(
      "Qualité audio",
    ),
    "common_audio_speed": MessageLookupByLibrary.simpleMessage("Vitesse"),
    "common_author": MessageLookupByLibrary.simpleMessage("UtopiaXC"),
    "common_cancel": MessageLookupByLibrary.simpleMessage("Annuler"),
    "common_clean": MessageLookupByLibrary.simpleMessage("Effacer"),
    "common_clone": MessageLookupByLibrary.simpleMessage("Cloner"),
    "common_close": MessageLookupByLibrary.simpleMessage("Fermer"),
    "common_collection": MessageLookupByLibrary.simpleMessage("Collection"),
    "common_collection_and_parts": MessageLookupByLibrary.simpleMessage(
      "Collection et parties",
    ),
    "common_comment": MessageLookupByLibrary.simpleMessage("Commentaires"),
    "common_confirm": MessageLookupByLibrary.simpleMessage("Confirmer"),
    "common_confirm_title": MessageLookupByLibrary.simpleMessage(
      "Confirmation",
    ),
    "common_confirm_to": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment",
    ),
    "common_confirm_to_end": MessageLookupByLibrary.simpleMessage(" ?"),
    "common_count_of_songs": MessageLookupByLibrary.simpleMessage("Titres"),
    "common_create": MessageLookupByLibrary.simpleMessage("Créer"),
    "common_custom": MessageLookupByLibrary.simpleMessage("Personnalisé"),
    "common_danmuku": MessageLookupByLibrary.simpleMessage("Danmaku"),
    "common_deselect_all": MessageLookupByLibrary.simpleMessage(
      "Tout désélectionner",
    ),
    "common_detail": MessageLookupByLibrary.simpleMessage("Détails"),
    "common_disable": MessageLookupByLibrary.simpleMessage("Désactiver"),
    "common_done": MessageLookupByLibrary.simpleMessage("Terminé"),
    "common_download": MessageLookupByLibrary.simpleMessage("Télécharger"),
    "common_downloaded": MessageLookupByLibrary.simpleMessage("Téléchargé"),
    "common_failed": MessageLookupByLibrary.simpleMessage("Échec"),
    "common_favourite": MessageLookupByLibrary.simpleMessage("Favori"),
    "common_favourite_folder": MessageLookupByLibrary.simpleMessage("Favoris"),
    "common_github": MessageLookupByLibrary.simpleMessage("GitHub"),
    "common_history": MessageLookupByLibrary.simpleMessage("Historique"),
    "common_int": MessageLookupByLibrary.simpleMessage("Entier"),
    "common_intro": MessageLookupByLibrary.simpleMessage("Présentation"),
    "common_limitation": MessageLookupByLibrary.simpleMessage("Limite"),
    "common_load_more": MessageLookupByLibrary.simpleMessage("Charger plus"),
    "common_loaded_failed": MessageLookupByLibrary.simpleMessage(
      "Échec du chargement",
    ),
    "common_local_song_list": MessageLookupByLibrary.simpleMessage(
      "Playlist locale",
    ),
    "common_lyrics": MessageLookupByLibrary.simpleMessage("Paroles"),
    "common_more": MessageLookupByLibrary.simpleMessage("Plus"),
    "common_network_error": MessageLookupByLibrary.simpleMessage(
      "Erreur réseau",
    ),
    "common_new_title": MessageLookupByLibrary.simpleMessage("Nouveau titre"),
    "common_new_title_input": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir un titre",
    ),
    "common_no_comment": MessageLookupByLibrary.simpleMessage(
      "Aucun commentaire",
    ),
    "common_no_data": MessageLookupByLibrary.simpleMessage("Aucune donnée"),
    "common_no_lyrics": MessageLookupByLibrary.simpleMessage("Aucune parole"),
    "common_no_title": MessageLookupByLibrary.simpleMessage("Sans titre"),
    "common_no_uploaded": MessageLookupByLibrary.simpleMessage(
      "Aucune publication",
    ),
    "common_none": MessageLookupByLibrary.simpleMessage("Aucun"),
    "common_open_in_bilibili": MessageLookupByLibrary.simpleMessage(
      "Ouvrir dans Bilibili",
    ),
    "common_parts": MessageLookupByLibrary.simpleMessage("Parties"),
    "common_play": MessageLookupByLibrary.simpleMessage("Lire"),
    "common_play_all": MessageLookupByLibrary.simpleMessage("Tout lire"),
    "common_please_input": MessageLookupByLibrary.simpleMessage(
      "Veuillez saisir",
    ),
    "common_private": MessageLookupByLibrary.simpleMessage("Privé"),
    "common_public": MessageLookupByLibrary.simpleMessage("Public"),
    "common_recommend": MessageLookupByLibrary.simpleMessage("Recommandations"),
    "common_refresh": MessageLookupByLibrary.simpleMessage("Actualiser"),
    "common_replace": MessageLookupByLibrary.simpleMessage("Remplacer"),
    "common_replace_playlist": MessageLookupByLibrary.simpleMessage(
      "Remplacer la playlist",
    ),
    "common_reset": MessageLookupByLibrary.simpleMessage("Réinitialiser"),
    "common_retract": MessageLookupByLibrary.simpleMessage("Réduire"),
    "common_retry": MessageLookupByLibrary.simpleMessage("Réessayer"),
    "common_save_in_bilibili_favourite_folder":
        MessageLookupByLibrary.simpleMessage(
          "Enregistrer dans les favoris Bilibili",
        ),
    "common_search": MessageLookupByLibrary.simpleMessage("Rechercher"),
    "common_select_all": MessageLookupByLibrary.simpleMessage(
      "Tout sélectionner",
    ),
    "common_subscribe": MessageLookupByLibrary.simpleMessage("Suivre"),
    "common_succeed": MessageLookupByLibrary.simpleMessage("Succès"),
    "common_tap_to_login": MessageLookupByLibrary.simpleMessage(
      "Appuyer pour se connecter",
    ),
    "common_time": MessageLookupByLibrary.simpleMessage("Durée"),
    "common_tips": MessageLookupByLibrary.simpleMessage("Astuces"),
    "common_title": MessageLookupByLibrary.simpleMessage("Utopia Music"),
    "common_under_development": MessageLookupByLibrary.simpleMessage(
      "En cours de développement",
    ),
    "common_unknown": MessageLookupByLibrary.simpleMessage("Inconnu"),
    "common_unsubscribe": MessageLookupByLibrary.simpleMessage(
      "Ne plus suivre",
    ),
    "common_uploaded": MessageLookupByLibrary.simpleMessage("Publié"),
    "connection_error_code": MessageLookupByLibrary.simpleMessage(
      "Code d\'erreur",
    ),
    "connection_error_detail": MessageLookupByLibrary.simpleMessage("Détail"),
    "connection_error_login_invalid": MessageLookupByLibrary.simpleMessage(
      "Échec de la session de connexion",
    ),
    "connection_error_login_invalid_description":
        MessageLookupByLibrary.simpleMessage(
          "Votre session a peut-être expiré ou été restreinte. Nous vous recommandons de vous reconnecter.",
        ),
    "connection_error_message": MessageLookupByLibrary.simpleMessage("Info"),
    "connection_error_update_no_github_connection":
        MessageLookupByLibrary.simpleMessage(
          "Impossible d\'accéder à GitHub, veuillez vérifier votre connexion réseau.",
        ),
    "connection_error_update_no_release": MessageLookupByLibrary.simpleMessage(
      "Aucune version publiée",
    ),
    "danmaku_add_keyword_hint": MessageLookupByLibrary.simpleMessage(
      "Ajouter un mot-clé",
    ),
    "danmaku_block_bottom": MessageLookupByLibrary.simpleMessage("Bloquer bas"),
    "danmaku_block_color": MessageLookupByLibrary.simpleMessage(
      "Bloquer couleur",
    ),
    "danmaku_block_scroll": MessageLookupByLibrary.simpleMessage(
      "Bloquer défilants",
    ),
    "danmaku_block_sender": MessageLookupByLibrary.simpleMessage(
      "Bloquer l\'auteur",
    ),
    "danmaku_block_text": MessageLookupByLibrary.simpleMessage(
      "Bloquer ce texte",
    ),
    "danmaku_block_top": MessageLookupByLibrary.simpleMessage("Bloquer haut"),
    "danmaku_blocked_senders_count": m0,
    "danmaku_filter_settings": MessageLookupByLibrary.simpleMessage(
      "Paramètres de filtre",
    ),
    "danmaku_filter_title": MessageLookupByLibrary.simpleMessage(
      "Filtres danmaku et sync",
    ),
    "danmaku_list_title": MessageLookupByLibrary.simpleMessage(
      "Liste des danmakus",
    ),
    "danmaku_local_keywords": MessageLookupByLibrary.simpleMessage(
      "Mots-clés bloqués",
    ),
    "danmaku_merge_duplicates": MessageLookupByLibrary.simpleMessage(
      "Fusionner les doublons",
    ),
    "danmaku_merge_on_screen": MessageLookupByLibrary.simpleMessage(
      "Fusionner à l\'écran",
    ),
    "danmaku_merge_on_screen_desc": MessageLookupByLibrary.simpleMessage(
      "Regrouper les danmakus identiques",
    ),
    "danmaku_no_match": MessageLookupByLibrary.simpleMessage("Aucun résultat"),
    "danmaku_none": MessageLookupByLibrary.simpleMessage("Aucun danmaku"),
    "danmaku_search_hint": MessageLookupByLibrary.simpleMessage(
      "Rechercher...",
    ),
    "danmaku_sync_cloud": MessageLookupByLibrary.simpleMessage(
      "Synchroniser les filtres cloud",
    ),
    "danmaku_sync_cloud_count": m1,
    "danmaku_sync_cloud_desc": MessageLookupByLibrary.simpleMessage(
      "Synchroniser les règles du compte",
    ),
    "danmaku_sync_cloud_done": MessageLookupByLibrary.simpleMessage(
      "Règles synchronisées",
    ),
    "danmaku_sync_cloud_login_required": MessageLookupByLibrary.simpleMessage(
      "Échec, veuillez vous connecter",
    ),
    "danmaku_sync_cloud_now": MessageLookupByLibrary.simpleMessage(
      "Synchroniser maintenant",
    ),
    "desktop_always_on_top": MessageLookupByLibrary.simpleMessage(
      "Toujours au premier plan",
    ),
    "desktop_always_on_top_desc": MessageLookupByLibrary.simpleMessage(
      "Garder la fenêtre au premier plan",
    ),
    "desktop_close_action": MessageLookupByLibrary.simpleMessage(
      "Action à la fermeture",
    ),
    "desktop_close_action_ask": MessageLookupByLibrary.simpleMessage(
      "Demander",
    ),
    "desktop_close_action_desc": MessageLookupByLibrary.simpleMessage(
      "Action lors de la fermeture",
    ),
    "desktop_close_action_exit": MessageLookupByLibrary.simpleMessage(
      "Quitter",
    ),
    "desktop_close_action_tray": MessageLookupByLibrary.simpleMessage("Barre"),
    "desktop_context_add_queue": MessageLookupByLibrary.simpleMessage(
      "Ajouter à la file d\'attente",
    ),
    "desktop_context_copied": MessageLookupByLibrary.simpleMessage(
      "Lien copié dans le presse-papiers",
    ),
    "desktop_context_copy_link": MessageLookupByLibrary.simpleMessage(
      "Copier le lien Bilibili",
    ),
    "desktop_context_play_next": MessageLookupByLibrary.simpleMessage(
      "Lire ensuite",
    ),
    "desktop_context_play_now": MessageLookupByLibrary.simpleMessage(
      "Lire maintenant",
    ),
    "desktop_context_remove_from_queue": MessageLookupByLibrary.simpleMessage(
      "Retirer de la file d\'attente",
    ),
    "desktop_context_view_detail": MessageLookupByLibrary.simpleMessage(
      "Voir les détails de la vidéo",
    ),
    "desktop_lyrics_color": MessageLookupByLibrary.simpleMessage(
      "Couleur des paroles sur le bureau",
    ),
    "desktop_lyrics_enable": MessageLookupByLibrary.simpleMessage(
      "Activer les paroles sur le bureau",
    ),
    "desktop_lyrics_enable_desc": MessageLookupByLibrary.simpleMessage(
      "Afficher les paroles flottantes",
    ),
    "desktop_lyrics_font_size": MessageLookupByLibrary.simpleMessage(
      "Taille de police des paroles sur le bureau",
    ),
    "desktop_lyrics_lock": MessageLookupByLibrary.simpleMessage(
      "Verrouiller les paroles sur le bureau (clic transparent)",
    ),
    "desktop_lyrics_lock_desc": MessageLookupByLibrary.simpleMessage(
      "Clics traversants ; déverrouiller depuis la barre",
    ),
    "desktop_lyrics_opacity": MessageLookupByLibrary.simpleMessage(
      "Opacité des paroles sur le bureau",
    ),
    "desktop_lyrics_section": MessageLookupByLibrary.simpleMessage(
      "Paroles sur le bureau",
    ),
    "desktop_minimize_to_tray": MessageLookupByLibrary.simpleMessage(
      "Réduire dans la zone de notification à la fermeture",
    ),
    "desktop_minimize_to_tray_desc": MessageLookupByLibrary.simpleMessage(
      "Réduire dans la barre et continuer la lecture",
    ),
    "desktop_nav_position": MessageLookupByLibrary.simpleMessage(
      "Position de la navigation",
    ),
    "desktop_nav_position_desc": MessageLookupByLibrary.simpleMessage(
      "Basculer entre barre supérieure et latérale",
    ),
    "desktop_nav_position_side": MessageLookupByLibrary.simpleMessage(
      "Sur le côté",
    ),
    "desktop_nav_position_top": MessageLookupByLibrary.simpleMessage("En haut"),
    "desktop_player_lyrics": MessageLookupByLibrary.simpleMessage("Paroles"),
    "desktop_player_speed": MessageLookupByLibrary.simpleMessage("Vitesse"),
    "desktop_sidebar_channels_section": MessageLookupByLibrary.simpleMessage(
      "Chaînes",
    ),
    "desktop_sidebar_downloads": MessageLookupByLibrary.simpleMessage(
      "Téléchargements",
    ),
    "desktop_sidebar_music_section": MessageLookupByLibrary.simpleMessage(
      "Musique",
    ),
    "desktop_sidebar_my_music": MessageLookupByLibrary.simpleMessage(
      "Ma musique",
    ),
    "desktop_sidebar_playlists": MessageLookupByLibrary.simpleMessage(
      "Playlists",
    ),
    "desktop_top_back": MessageLookupByLibrary.simpleMessage("Retour"),
    "desktop_tray_quit": MessageLookupByLibrary.simpleMessage(
      "Quitter Utopia Music",
    ),
    "desktop_tray_show_hide": MessageLookupByLibrary.simpleMessage(
      "Afficher / Masquer la fenêtre",
    ),
    "desktop_ui_scale": MessageLookupByLibrary.simpleMessage(
      "Échelle de l\'interface",
    ),
    "desktop_ui_scale_desc": MessageLookupByLibrary.simpleMessage(
      "Échelle de l\'interface (80%–150%)",
    ),
    "desktop_ui_scale_reset": MessageLookupByLibrary.simpleMessage(
      "Réinitialiser",
    ),
    "desktop_volume": MessageLookupByLibrary.simpleMessage("Volume"),
    "dialog_source_invalid": MessageLookupByLibrary.simpleMessage(
      "Source invalide",
    ),
    "dialog_source_invalid_description": MessageLookupByLibrary.simpleMessage(
      "Ressource illisible. Ignorer et nettoyer automatiquement ?",
    ),
    "discover_badge_music_pick": MessageLookupByLibrary.simpleMessage(
      "Sélection",
    ),
    "discover_featured": MessageLookupByLibrary.simpleMessage("En vedette"),
    "discover_featured_podcasts": MessageLookupByLibrary.simpleMessage(
      "Podcasts à la une",
    ),
    "discover_new_tab_debut": MessageLookupByLibrary.simpleMessage("Sorties"),
    "discover_new_tab_kichiku_zone": MessageLookupByLibrary.simpleMessage(
      "Zone Kichiku",
    ),
    "discover_new_tab_music_zone": MessageLookupByLibrary.simpleMessage(
      "Zone musique",
    ),
    "discover_play_all_count": m2,
    "discover_podcast_acg": MessageLookupByLibrary.simpleMessage(
      "Discussion ACG",
    ),
    "discover_podcast_audiobooks": MessageLookupByLibrary.simpleMessage(
      "Livres audio",
    ),
    "discover_podcast_radio": MessageLookupByLibrary.simpleMessage("Radio"),
    "discover_podcast_storytelling": MessageLookupByLibrary.simpleMessage(
      "Contes",
    ),
    "discover_podcast_tech_culture": MessageLookupByLibrary.simpleMessage(
      "Tech & Culture",
    ),
    "discover_refresh_last_read": MessageLookupByLibrary.simpleMessage(
      "Lu jusqu\'ici · Appuyer pour actualiser",
    ),
    "discover_section_bili_feed_subtitle": MessageLookupByLibrary.simpleMessage(
      "Flux personnalisé",
    ),
    "discover_section_bili_feed_title": MessageLookupByLibrary.simpleMessage(
      "Flux Bilibili",
    ),
    "discover_section_hot_subtitle": MessageLookupByLibrary.simpleMessage(
      "Top musique Bilibili",
    ),
    "discover_section_hot_title": MessageLookupByLibrary.simpleMessage(
      "Titres phares",
    ),
    "discover_section_new_zone": MessageLookupByLibrary.simpleMessage(
      "Nouveautés musicales",
    ),
    "discover_section_podcasts_subtitle": MessageLookupByLibrary.simpleMessage(
      "Émissions et radio",
    ),
    "discover_section_roam_subtitle": MessageLookupByLibrary.simpleMessage(
      "Nouveautés et zone",
    ),
    "discover_section_roam_title": MessageLookupByLibrary.simpleMessage(
      "Exploration",
    ),
    "discover_tab_channels": MessageLookupByLibrary.simpleMessage("Chaînes"),
    "discover_tab_for_you": MessageLookupByLibrary.simpleMessage("Pour vous"),
    "discover_tab_hot": MessageLookupByLibrary.simpleMessage("Tendances"),
    "discover_tab_new": MessageLookupByLibrary.simpleMessage("Nouveautés"),
    "discover_tab_podcasts": MessageLookupByLibrary.simpleMessage("Podcasts"),
    "discover_views_count": m3,
    "discover_views_ten_thousand": m4,
    "item_options_add_to_play_list": MessageLookupByLibrary.simpleMessage(
      "Ajouter à la playlist",
    ),
    "live_badge_followed": MessageLookupByLibrary.simpleMessage("Suivi"),
    "live_badge_live": MessageLookupByLibrary.simpleMessage("EN DIRECT"),
    "live_enter_room": MessageLookupByLibrary.simpleMessage(
      "Entrer dans le salon Live",
    ),
    "live_followed_empty": MessageLookupByLibrary.simpleMessage(
      "Aucun créateur suivi n\'est en direct",
    ),
    "live_followed_section": MessageLookupByLibrary.simpleMessage(
      "Salons Live suivis",
    ),
    "live_recommend_section": MessageLookupByLibrary.simpleMessage(
      "Salons Live recommandés",
    ),
    "live_search_hint": MessageLookupByLibrary.simpleMessage(
      "Rechercher des salons Live",
    ),
    "live_stop_listening": MessageLookupByLibrary.simpleMessage(
      "Arrêter le Live",
    ),
    "live_stream_load_failed": MessageLookupByLibrary.simpleMessage(
      "Échec du chargement du flux audio Live",
    ),
    "number_hundred_million": MessageLookupByLibrary.simpleMessage("100M"),
    "number_million": MessageLookupByLibrary.simpleMessage("M"),
    "number_ten_million": MessageLookupByLibrary.simpleMessage("10M"),
    "number_ten_thousand": MessageLookupByLibrary.simpleMessage("10K"),
    "number_thousand": MessageLookupByLibrary.simpleMessage("K"),
    "pages_discover_category_feed": MessageLookupByLibrary.simpleMessage(
      "Fil d\'actualité",
    ),
    "pages_discover_category_history": MessageLookupByLibrary.simpleMessage(
      "Historique",
    ),
    "pages_discover_category_kichiku_rank":
        MessageLookupByLibrary.simpleMessage("Classement Kichiku"),
    "pages_discover_category_live": MessageLookupByLibrary.simpleMessage(
      "Live",
    ),
    "pages_discover_category_music_rank": MessageLookupByLibrary.simpleMessage(
      "Classement Musique",
    ),
    "pages_discover_category_rank": MessageLookupByLibrary.simpleMessage(
      "Classement",
    ),
    "pages_discover_category_recommend": MessageLookupByLibrary.simpleMessage(
      "Recommandations",
    ),
    "pages_discover_category_subscribe": MessageLookupByLibrary.simpleMessage(
      "Abonnements",
    ),
    "pages_discover_error_network": MessageLookupByLibrary.simpleMessage(
      "Erreur réseau ou API restreinte. Veuillez réessayer.",
    ),
    "pages_discover_error_rank_risk": MessageLookupByLibrary.simpleMessage(
      "Erreur réseau ou API restreinte. Veuillez réessayer.\nLes classements ont des restrictions strictes. Essayez de vous connecter si ce n\'est pas déjà fait.",
    ),
    "pages_discover_feed_not_logged_in": MessageLookupByLibrary.simpleMessage(
      "Non connecté. Impossible d\'afficher le fil d\'actualité.",
    ),
    "pages_discover_history_not_logged_in":
        MessageLookupByLibrary.simpleMessage(
          "Non connecté. Impossible d\'afficher l\'historique.",
        ),
    "pages_discover_live_developing": MessageLookupByLibrary.simpleMessage(
      "Fonctionnalité Live en cours de développement",
    ),
    "pages_discover_refresh_toast": MessageLookupByLibrary.simpleMessage(
      "Appuyez à nouveau pour actualiser",
    ),
    "pages_discover_refresh_too_frequent": MessageLookupByLibrary.simpleMessage(
      "Appuyez à nouveau pour actualiser",
    ),
    "pages_discover_subscribe_not_logged_in":
        MessageLookupByLibrary.simpleMessage(
          "Non connecté. Impossible d\'afficher la liste des abonnements.",
        ),
    "pages_discover_tag_feed": MessageLookupByLibrary.simpleMessage(
      "Fil d\'actualité",
    ),
    "pages_discover_tag_live": MessageLookupByLibrary.simpleMessage("Live"),
    "pages_discover_tag_ranking": MessageLookupByLibrary.simpleMessage(
      "Classement",
    ),
    "pages_discover_tag_ranking_category_kichiku":
        MessageLookupByLibrary.simpleMessage("Classement Kichiku"),
    "pages_discover_tag_ranking_category_music":
        MessageLookupByLibrary.simpleMessage("Classement Musique"),
    "pages_libiray_create_local_song_list":
        MessageLookupByLibrary.simpleMessage("Créer une playlist locale"),
    "pages_libiray_create_online_bilibili_folder":
        MessageLookupByLibrary.simpleMessage("Créer des favoris Bilibili"),
    "pages_library_category_collections": MessageLookupByLibrary.simpleMessage(
      "Collections",
    ),
    "pages_library_category_create_local": MessageLookupByLibrary.simpleMessage(
      "Nouvelle playlist",
    ),
    "pages_library_category_empty_local": MessageLookupByLibrary.simpleMessage(
      "Aucune playlist locale",
    ),
    "pages_library_category_empty_online": m5,
    "pages_library_category_empty_parts": MessageLookupByLibrary.simpleMessage(
      "Aucune collection multi-parties locale pour le moment. Vous pouvez enregistrer des vidéos multi-parties dans votre liste locale depuis le lecteur.",
    ),
    "pages_library_category_favorites": MessageLookupByLibrary.simpleMessage(
      "Favoris",
    ),
    "pages_library_category_go_bilibili": MessageLookupByLibrary.simpleMessage(
      "Aller sur Bilibili",
    ),
    "pages_library_category_local": MessageLookupByLibrary.simpleMessage(
      "Playlists locales",
    ),
    "pages_library_category_login": MessageLookupByLibrary.simpleMessage(
      "Se connecter",
    ),
    "pages_library_category_not_logged_in":
        MessageLookupByLibrary.simpleMessage(
          "Non connecté. Veuillez vous connecter pour voir le contenu.",
        ),
    "pages_library_download_action_add_to_playlist":
        MessageLookupByLibrary.simpleMessage("Ajouter à la file de lecture"),
    "pages_library_download_action_add_to_sheet":
        MessageLookupByLibrary.simpleMessage("Ajouter à une playlist"),
    "pages_library_download_action_cancel":
        MessageLookupByLibrary.simpleMessage("Annuler le téléchargement"),
    "pages_library_download_action_delete":
        MessageLookupByLibrary.simpleMessage("Supprimer"),
    "pages_library_download_action_detail":
        MessageLookupByLibrary.simpleMessage("Voir les détails"),
    "pages_library_download_delete_all": MessageLookupByLibrary.simpleMessage(
      "Tout supprimer",
    ),
    "pages_library_download_delete_all_confirm":
        MessageLookupByLibrary.simpleMessage(
          "Voulez-vous vraiment supprimer toutes les tâches de téléchargement et les fichiers ?",
        ),
    "pages_library_download_empty": MessageLookupByLibrary.simpleMessage(
      "Aucun téléchargement",
    ),
    "pages_library_download_manager": MessageLookupByLibrary.simpleMessage(
      "Gestionnaire de téléchargements",
    ),
    "pages_library_download_pause_all": MessageLookupByLibrary.simpleMessage(
      "Tout mettre en pause",
    ),
    "pages_library_download_pause_all_confirm":
        MessageLookupByLibrary.simpleMessage(
          "Voulez-vous vraiment mettre en pause tous les téléchargements en cours ?",
        ),
    "pages_library_download_resume_all": MessageLookupByLibrary.simpleMessage(
      "Tout reprendre",
    ),
    "pages_library_download_resume_all_confirm":
        MessageLookupByLibrary.simpleMessage(
          "Voulez-vous vraiment reprendre tous les téléchargements ?",
        ),
    "pages_library_download_status_completed":
        MessageLookupByLibrary.simpleMessage("Téléchargé"),
    "pages_library_download_status_downloading":
        MessageLookupByLibrary.simpleMessage("Téléchargement"),
    "pages_library_download_status_failed":
        MessageLookupByLibrary.simpleMessage("Échec"),
    "pages_library_download_status_queued":
        MessageLookupByLibrary.simpleMessage("En attente"),
    "pages_library_online_clone": MessageLookupByLibrary.simpleMessage(
      "Cloner la playlist",
    ),
    "pages_library_online_clone_confirm": m6,
    "pages_library_online_clone_failed": m7,
    "pages_library_online_clone_success": MessageLookupByLibrary.simpleMessage(
      "Clonée en playlist locale",
    ),
    "pages_library_online_delete_failed": MessageLookupByLibrary.simpleMessage(
      "Échec de la suppression",
    ),
    "pages_library_online_delete_fav": MessageLookupByLibrary.simpleMessage(
      "Supprimer les favoris",
    ),
    "pages_library_online_delete_fav_confirm":
        MessageLookupByLibrary.simpleMessage(
          "Supprimer ce dossier de favoris ? Cette action est irréversible.",
        ),
    "pages_library_online_delete_success": MessageLookupByLibrary.simpleMessage(
      "Supprimé avec succès",
    ),
    "pages_library_online_edit_failed": MessageLookupByLibrary.simpleMessage(
      "Échec de la modification",
    ),
    "pages_library_online_edit_fav": MessageLookupByLibrary.simpleMessage(
      "Modifier les favoris",
    ),
    "pages_library_online_edit_intro": MessageLookupByLibrary.simpleMessage(
      "Présentation",
    ),
    "pages_library_online_edit_public": MessageLookupByLibrary.simpleMessage(
      "Favoris publics",
    ),
    "pages_library_online_edit_save": MessageLookupByLibrary.simpleMessage(
      "Enregistrer",
    ),
    "pages_library_online_edit_success": MessageLookupByLibrary.simpleMessage(
      "Modifié avec succès",
    ),
    "pages_library_online_edit_title": MessageLookupByLibrary.simpleMessage(
      "Titre",
    ),
    "pages_library_online_remove_failed": MessageLookupByLibrary.simpleMessage(
      "Échec du retrait",
    ),
    "pages_library_online_remove_success": MessageLookupByLibrary.simpleMessage(
      "Retirée",
    ),
    "pages_library_online_remove_video": MessageLookupByLibrary.simpleMessage(
      "Retirer la vidéo",
    ),
    "pages_library_online_remove_video_confirm": m8,
    "pages_library_playlist_create": MessageLookupByLibrary.simpleMessage(
      "Créer une playlist",
    ),
    "pages_library_playlist_delete_confirm": m9,
    "pages_library_playlist_desc": MessageLookupByLibrary.simpleMessage(
      "Description (facultatif)",
    ),
    "pages_library_playlist_download_confirm":
        MessageLookupByLibrary.simpleMessage("Télécharger cette playlist ?"),
    "pages_library_playlist_download_started":
        MessageLookupByLibrary.simpleMessage(
          "Tous les titres ont été ajoutés à la file de téléchargement",
        ),
    "pages_library_playlist_edit": MessageLookupByLibrary.simpleMessage(
      "Modifier la playlist",
    ),
    "pages_library_playlist_empty": MessageLookupByLibrary.simpleMessage(
      "Aucun titre",
    ),
    "pages_library_playlist_menu_remove": MessageLookupByLibrary.simpleMessage(
      "Retirer de la playlist",
    ),
    "pages_library_playlist_menu_rename": MessageLookupByLibrary.simpleMessage(
      "Renommer",
    ),
    "pages_library_playlist_menu_reset_title":
        MessageLookupByLibrary.simpleMessage("Rétablir le titre d\'origine"),
    "pages_library_playlist_name": MessageLookupByLibrary.simpleMessage(
      "Nom de la playlist",
    ),
    "pages_library_playlist_play_replace_confirm":
        MessageLookupByLibrary.simpleMessage(
          "La playlist actuelle n\'est pas vide. La remplacer ?",
        ),
    "pages_library_playlist_rename_dialog_label":
        MessageLookupByLibrary.simpleMessage("Titre"),
    "pages_library_playlist_rename_dialog_title":
        MessageLookupByLibrary.simpleMessage("Renommer"),
    "pages_lock_screen_locked": MessageLookupByLibrary.simpleMessage(
      "Application verrouillée",
    ),
    "pages_lock_screen_unlock": MessageLookupByLibrary.simpleMessage(
      "Déverrouiller",
    ),
    "pages_search_hint_search_input": MessageLookupByLibrary.simpleMessage(
      "Rechercher...",
    ),
    "pages_search_no_result": MessageLookupByLibrary.simpleMessage(
      "Aucun résultat, probablement en raison d\'un problème réseau ou d\'une restriction d\'API. Veuillez réessayer.\nSi vous n\'êtes pas connecté, essayez de vous connecter et de réessayer.",
    ),
    "pages_search_tag_collection": MessageLookupByLibrary.simpleMessage(
      "Collection",
    ),
    "pages_search_tag_live": MessageLookupByLibrary.simpleMessage("Live"),
    "pages_search_tag_user": MessageLookupByLibrary.simpleMessage(
      "Utilisateur",
    ),
    "pages_search_tag_video": MessageLookupByLibrary.simpleMessage("Vidéo"),
    "pages_search_tag_video_hint": MessageLookupByLibrary.simpleMessage(
      "Saisissez des mots-clés pour rechercher",
    ),
    "pages_settings_about_agree": MessageLookupByLibrary.simpleMessage(
      "Accepter",
    ),
    "pages_settings_about_check_update": MessageLookupByLibrary.simpleMessage(
      "Vérifier les mises à jour",
    ),
    "pages_settings_about_developer": MessageLookupByLibrary.simpleMessage(
      "Développeur",
    ),
    "pages_settings_about_disagree_and_exit":
        MessageLookupByLibrary.simpleMessage("Refuser et quitter"),
    "pages_settings_about_eurl": MessageLookupByLibrary.simpleMessage("EULA"),
    "pages_settings_about_github": MessageLookupByLibrary.simpleMessage(
      "GitHub",
    ),
    "pages_settings_about_open_source_license":
        MessageLookupByLibrary.simpleMessage("Licences open source"),
    "pages_settings_about_qa": MessageLookupByLibrary.simpleMessage("Q&A"),
    "pages_settings_appearance_always_turn_on":
        MessageLookupByLibrary.simpleMessage("Garder l\'écran allumé"),
    "pages_settings_appearance_always_turn_on_description":
        MessageLookupByLibrary.simpleMessage(
          "Empêcher la mise en veille de l\'écran pendant la lecture.",
        ),
    "pages_settings_appearance_dark_mode": MessageLookupByLibrary.simpleMessage(
      "Mode sombre",
    ),
    "pages_settings_appearance_dark_mode_dark":
        MessageLookupByLibrary.simpleMessage("Toujours sombre"),
    "pages_settings_appearance_dark_mode_light":
        MessageLookupByLibrary.simpleMessage("Toujours clair"),
    "pages_settings_appearance_dark_mode_system":
        MessageLookupByLibrary.simpleMessage("Suivre le système"),
    "pages_settings_appearance_experimental":
        MessageLookupByLibrary.simpleMessage("Expérimental"),
    "pages_settings_appearance_global": MessageLookupByLibrary.simpleMessage(
      "Global",
    ),
    "pages_settings_appearance_legacy_ui": MessageLookupByLibrary.simpleMessage(
      "UI classique",
    ),
    "pages_settings_appearance_legacy_ui_desc":
        MessageLookupByLibrary.simpleMessage(
          "Utiliser l\'interface de la v1.0.0 et antérieure",
        ),
    "pages_settings_appearance_liquid_glass":
        MessageLookupByLibrary.simpleMessage("Verre liquide"),
    "pages_settings_appearance_liquid_glass_desc":
        MessageLookupByLibrary.simpleMessage(
          "Refonte de l\'interface avec iOS 26 Liquid Glass",
        ),
    "pages_settings_appearance_liquid_glass_low_power":
        MessageLookupByLibrary.simpleMessage("Mode économie"),
    "pages_settings_appearance_liquid_glass_low_power_desc":
        MessageLookupByLibrary.simpleMessage(
          "Réduire les effets de verre pour alléger le rendu",
        ),
    "pages_settings_appearance_liquid_glass_quality":
        MessageLookupByLibrary.simpleMessage("Qualité Liquid Glass"),
    "pages_settings_appearance_liquid_glass_quality_balanced":
        MessageLookupByLibrary.simpleMessage("Équilibré (Défaut)"),
    "pages_settings_appearance_liquid_glass_quality_desc":
        MessageLookupByLibrary.simpleMessage(
          "Ajuster la lisibilité, les effets optiques et l\'autonomie",
        ),
    "pages_settings_appearance_liquid_glass_quality_high":
        MessageLookupByLibrary.simpleMessage("Haute qualité"),
    "pages_settings_appearance_liquid_glass_quality_low":
        MessageLookupByLibrary.simpleMessage("Économie"),
    "pages_settings_appearance_monet_active":
        MessageLookupByLibrary.simpleMessage(
          "Utilise la palette du fond d\'écran système",
        ),
    "pages_settings_appearance_monet_color":
        MessageLookupByLibrary.simpleMessage("Couleur dynamique"),
    "pages_settings_appearance_monet_color_desc":
        MessageLookupByLibrary.simpleMessage(
          "Adapter la palette du thème au fond d\'écran système",
        ),
    "pages_settings_appearance_monet_disabled_by_glass":
        MessageLookupByLibrary.simpleMessage(
          "Désactivé lorsque Verre liquide est actif",
        ),
    "pages_settings_appearance_music_player_mode":
        MessageLookupByLibrary.simpleMessage("Style lecteur de musique"),
    "pages_settings_appearance_music_player_mode_desc":
        MessageLookupByLibrary.simpleMessage(
          "Basculer Découvrir vers une présentation lecteur de musique et podcasts tout en conservant les chaînes Bilibili",
        ),
    "pages_settings_appearance_pages": MessageLookupByLibrary.simpleMessage(
      "Pages",
    ),
    "pages_settings_appearance_pickup_color":
        MessageLookupByLibrary.simpleMessage("Choisir une couleur"),
    "pages_settings_appearance_player": MessageLookupByLibrary.simpleMessage(
      "Lecteur",
    ),
    "pages_settings_appearance_player_background":
        MessageLookupByLibrary.simpleMessage("Arrière-plan du lecteur"),
    "pages_settings_appearance_player_background_blur":
        MessageLookupByLibrary.simpleMessage("Flou"),
    "pages_settings_appearance_player_background_description":
        MessageLookupByLibrary.simpleMessage(
          "Choisir le style d\'arrière-plan du lecteur",
        ),
    "pages_settings_appearance_player_background_gaussian_blur":
        MessageLookupByLibrary.simpleMessage("Flou gaussien"),
    "pages_settings_appearance_player_background_gradient":
        MessageLookupByLibrary.simpleMessage("Dégradé"),
    "pages_settings_appearance_player_background_none":
        MessageLookupByLibrary.simpleMessage("Aucun"),
    "pages_settings_appearance_startup_page":
        MessageLookupByLibrary.simpleMessage("Page de démarrage"),
    "pages_settings_appearance_startup_page_discover":
        MessageLookupByLibrary.simpleMessage("Découvrir"),
    "pages_settings_appearance_startup_page_discover_order":
        MessageLookupByLibrary.simpleMessage("Ordre de la page Découvrir"),
    "pages_settings_appearance_startup_page_discover_order_hide_ask":
        MessageLookupByLibrary.simpleMessage(
          "Masquer ce widget dans Découvrir ?",
        ),
    "pages_settings_appearance_startup_page_discover_order_show_ask":
        MessageLookupByLibrary.simpleMessage(
          "Afficher ce widget dans Découvrir ?",
        ),
    "pages_settings_appearance_startup_page_library":
        MessageLookupByLibrary.simpleMessage("Bibliothèque"),
    "pages_settings_appearance_startup_page_library_order":
        MessageLookupByLibrary.simpleMessage("Ordre de la page Bibliothèque"),
    "pages_settings_appearance_startup_page_library_order_collection":
        MessageLookupByLibrary.simpleMessage("Collections"),
    "pages_settings_appearance_startup_page_library_order_folder":
        MessageLookupByLibrary.simpleMessage("Favoris"),
    "pages_settings_appearance_startup_page_library_order_hide":
        MessageLookupByLibrary.simpleMessage("Masquer le widget"),
    "pages_settings_appearance_startup_page_library_order_hide_ask":
        MessageLookupByLibrary.simpleMessage(
          "Masquer ce widget dans Bibliothèque ?",
        ),
    "pages_settings_appearance_startup_page_library_order_show":
        MessageLookupByLibrary.simpleMessage("Afficher le widget"),
    "pages_settings_appearance_startup_page_library_order_show_ask":
        MessageLookupByLibrary.simpleMessage(
          "Afficher ce widget dans Bibliothèque ?",
        ),
    "pages_settings_appearance_startup_page_library_order_songlist":
        MessageLookupByLibrary.simpleMessage("Playlist locale"),
    "pages_settings_appearance_theme_color":
        MessageLookupByLibrary.simpleMessage("Couleur du thème"),
    "pages_settings_appearance_track_list_style":
        MessageLookupByLibrary.simpleMessage("Style de liste des titres"),
    "pages_settings_appearance_track_list_style_card":
        MessageLookupByLibrary.simpleMessage("Liste en cartes"),
    "pages_settings_appearance_track_list_style_grid":
        MessageLookupByLibrary.simpleMessage("Grille de cartes"),
    "pages_settings_appearance_track_list_style_seamless":
        MessageLookupByLibrary.simpleMessage("Liste continue"),
    "pages_settings_tag_about": MessageLookupByLibrary.simpleMessage(
      "À propos",
    ),
    "pages_settings_tag_appearance": MessageLookupByLibrary.simpleMessage(
      "Apparence",
    ),
    "pages_settings_tag_download": MessageLookupByLibrary.simpleMessage(
      "Téléchargements",
    ),
    "pages_settings_tag_download_cache_clear_cache":
        MessageLookupByLibrary.simpleMessage("Vider le cache musical"),
    "pages_settings_tag_download_cache_clear_cache_cleared":
        MessageLookupByLibrary.simpleMessage("Cache vidé"),
    "pages_settings_tag_download_cache_clear_cache_description":
        MessageLookupByLibrary.simpleMessage("Supprimer les pistes en cache ?"),
    "pages_settings_tag_download_cache_used":
        MessageLookupByLibrary.simpleMessage("Utilisé"),
    "pages_settings_tag_download_clear": MessageLookupByLibrary.simpleMessage(
      "Supprimer tous les téléchargements",
    ),
    "pages_settings_tag_download_default_quality":
        MessageLookupByLibrary.simpleMessage(
          "Qualité de téléchargement par défaut",
        ),
    "pages_settings_tag_download_download_clear_downloaded":
        MessageLookupByLibrary.simpleMessage(
          "Supprimer tous les téléchargements",
        ),
    "pages_settings_tag_download_download_clear_downloaded_cleared":
        MessageLookupByLibrary.simpleMessage("Téléchargements supprimés"),
    "pages_settings_tag_download_download_clear_downloaded_description":
        MessageLookupByLibrary.simpleMessage(
          "Supprimer tous les téléchargements ?",
        ),
    "pages_settings_tag_download_other_cache_cannot_less_than_10":
        MessageLookupByLibrary.simpleMessage(
          "Le cache ne peut pas être inférieur à 10MB",
        ),
    "pages_settings_tag_download_other_cache_clean_cleaned":
        MessageLookupByLibrary.simpleMessage("Nettoyé"),
    "pages_settings_tag_download_other_cache_clean_description_dialog":
        MessageLookupByLibrary.simpleMessage(
          "Vider le cache d\'images et de pages ?",
        ),
    "pages_settings_tag_download_other_cache_clean_dialog":
        MessageLookupByLibrary.simpleMessage("Vider les autres caches"),
    "pages_settings_tag_download_other_limitation_description":
        MessageLookupByLibrary.simpleMessage(
          "Cache des images, des états et de la base de données",
        ),
    "pages_settings_tag_download_other_limitation_title":
        MessageLookupByLibrary.simpleMessage("Limite des autres caches"),
    "pages_settings_tag_download_other_set_limitation_dialog_title":
        MessageLookupByLibrary.simpleMessage(
          "Définir la limite des autres caches",
        ),
    "pages_settings_tag_download_other_set_limitation_min":
        MessageLookupByLibrary.simpleMessage("Minimum"),
    "pages_settings_tag_download_other_title":
        MessageLookupByLibrary.simpleMessage("Autres caches"),
    "pages_settings_tag_download_performance":
        MessageLookupByLibrary.simpleMessage("Performances et téléchargement"),
    "pages_settings_tag_download_performance_cache":
        MessageLookupByLibrary.simpleMessage("Cache"),
    "pages_settings_tag_download_performance_cache_limit":
        MessageLookupByLibrary.simpleMessage("Limite du cache"),
    "pages_settings_tag_download_performance_cache_limit_description":
        MessageLookupByLibrary.simpleMessage(
          "Le cache réduit la consommation de données",
        ),
    "pages_settings_tag_general": MessageLookupByLibrary.simpleMessage(
      "Général",
    ),
    "pages_settings_tag_general_development":
        MessageLookupByLibrary.simpleMessage("Options développeur"),
    "pages_settings_tag_general_development_debug":
        MessageLookupByLibrary.simpleMessage("Mode débogage"),
    "pages_settings_tag_general_development_enable_alert":
        MessageLookupByLibrary.simpleMessage(
          "L\'activation du mode débogage affichera les journaux dans la console, pouvant contenir des informations sensibles. Veuillez n\'activer cette option que pour des tests ou lors de l\'exportation de journaux pour signaler un bug.",
        ),
    "pages_settings_tag_general_development_enabled_toast":
        MessageLookupByLibrary.simpleMessage(
          "Mode débogage activé. Un redémarrage est recommandé pour que la sortie console prenne effet.",
        ),
    "pages_settings_tag_general_development_log_export":
        MessageLookupByLibrary.simpleMessage("Exporter les journaux"),
    "pages_settings_tag_general_development_log_level":
        MessageLookupByLibrary.simpleMessage("Niveau de journalisation"),
    "pages_settings_tag_general_development_log_level_debug":
        MessageLookupByLibrary.simpleMessage("Débogage"),
    "pages_settings_tag_general_development_log_level_error":
        MessageLookupByLibrary.simpleMessage("Erreur"),
    "pages_settings_tag_general_development_log_level_info":
        MessageLookupByLibrary.simpleMessage("Info"),
    "pages_settings_tag_general_development_log_level_verbose":
        MessageLookupByLibrary.simpleMessage("Détaillé"),
    "pages_settings_tag_general_development_log_level_warning":
        MessageLookupByLibrary.simpleMessage("Avertissement"),
    "pages_settings_tag_general_global": MessageLookupByLibrary.simpleMessage(
      "Global",
    ),
    "pages_settings_tag_general_global_language":
        MessageLookupByLibrary.simpleMessage("Langue"),
    "pages_settings_tag_general_global_language_system":
        MessageLookupByLibrary.simpleMessage("Suivre le système"),
    "pages_settings_tag_general_initial": MessageLookupByLibrary.simpleMessage(
      "Initialisation",
    ),
    "pages_settings_tag_general_initial_reset_app":
        MessageLookupByLibrary.simpleMessage("Réinitialiser l\'application"),
    "pages_settings_tag_general_initial_reset_app_alert_message":
        MessageLookupByLibrary.simpleMessage(
          "Effacer toutes les données et redémarrer ?",
        ),
    "pages_settings_tag_general_initial_reset_settings":
        MessageLookupByLibrary.simpleMessage("Réinitialiser les paramètres"),
    "pages_settings_tag_general_initial_reset_settings_alert_message":
        MessageLookupByLibrary.simpleMessage(
          "Réinitialiser les paramètres par défaut ?\n(L\'état de connexion et les playlists locales ne seront pas effacés)",
        ),
    "pages_settings_tag_general_update": MessageLookupByLibrary.simpleMessage(
      "Mises à jour",
    ),
    "pages_settings_tag_general_update_auto_check":
        MessageLookupByLibrary.simpleMessage(
          "Vérifier automatiquement les mises à jour",
        ),
    "pages_settings_tag_general_update_check_beta":
        MessageLookupByLibrary.simpleMessage("Vérifier les mises à jour bêta"),
    "pages_settings_tag_network": MessageLookupByLibrary.simpleMessage(
      "Réseau",
    ),
    "pages_settings_tag_network_interface_request":
        MessageLookupByLibrary.simpleMessage("Requête API"),
    "pages_settings_tag_network_interface_request_retry":
        MessageLookupByLibrary.simpleMessage("Nombre de tentatives"),
    "pages_settings_tag_network_interface_request_retry_description":
        MessageLookupByLibrary.simpleMessage(
          "Nouvelles tentatives en cas d\'erreur réseau ou d\'échec d\'analyse",
        ),
    "pages_settings_tag_network_play_history":
        MessageLookupByLibrary.simpleMessage("Historique"),
    "pages_settings_tag_network_play_history_location":
        MessageLookupByLibrary.simpleMessage(
          "Synchroniser la position de lecture en ligne",
        ),
    "pages_settings_tag_network_play_history_location_description":
        MessageLookupByLibrary.simpleMessage("Reprendre depuis l\'historique"),
    "pages_settings_tag_network_play_history_report":
        MessageLookupByLibrary.simpleMessage(
          "Signaler l\'historique de lecture",
        ),
    "pages_settings_tag_network_play_history_report_delay":
        MessageLookupByLibrary.simpleMessage("Délai de signalement"),
    "pages_settings_tag_network_play_history_report_delay_description":
        MessageLookupByLibrary.simpleMessage("Délai avant signalement"),
    "pages_settings_tag_network_play_history_report_description":
        MessageLookupByLibrary.simpleMessage(
          "Synchroniser l\'historique de lecture avec Bilibili",
        ),
    "pages_settings_tag_network_request_delay":
        MessageLookupByLibrary.simpleMessage("Délai entre requêtes"),
    "pages_settings_tag_network_request_delay_description":
        MessageLookupByLibrary.simpleMessage("Réduit le risque de blocage"),
    "pages_settings_tag_player": MessageLookupByLibrary.simpleMessage(
      "Lecteur",
    ),
    "pages_settings_tag_player_auto_next": MessageLookupByLibrary.simpleMessage(
      "Enchaînement auto",
    ),
    "pages_settings_tag_player_auto_next_suggest":
        MessageLookupByLibrary.simpleMessage("Recommander le suivant"),
    "pages_settings_tag_player_auto_next_suggest_description":
        MessageLookupByLibrary.simpleMessage(
          "Charger les recommandations suivantes",
        ),
    "pages_settings_tag_player_auto_next_suggest_dialog_msg":
        MessageLookupByLibrary.simpleMessage(
          "Si cette option est activée, le passage à la vidéo suivante récupérera automatiquement les recommandations et remplacera la playlist actuelle.\n\nCela entre en conflit avec le mode boucle. L\'activation de cette option désactivera le mode boucle et prendra le contrôle de la playlist.",
        ),
    "pages_settings_tag_player_codec": MessageLookupByLibrary.simpleMessage(
      "Codec",
    ),
    "pages_settings_tag_player_codec_clear_unavailable":
        MessageLookupByLibrary.simpleMessage(
          "Ignorer les titres indisponibles",
        ),
    "pages_settings_tag_player_codec_clear_unavailable_description":
        MessageLookupByLibrary.simpleMessage(
          "Ignorer et supprimer les pistes indisponibles",
        ),
    "pages_settings_tag_player_codec_online_default_quality":
        MessageLookupByLibrary.simpleMessage("Qualité en ligne par défaut"),
    "pages_settings_tag_player_comment": MessageLookupByLibrary.simpleMessage(
      "Commentaires",
    ),
    "pages_settings_tag_player_comment_description":
        MessageLookupByLibrary.simpleMessage(
          "Afficher l\'onglet des commentaires dans les détails de la vidéo",
        ),
    "pages_settings_tag_player_comment_title":
        MessageLookupByLibrary.simpleMessage("Afficher les commentaires"),
    "pages_settings_tag_player_control": MessageLookupByLibrary.simpleMessage(
      "Contrôle",
    ),
    "pages_settings_tag_player_control_auto_play":
        MessageLookupByLibrary.simpleMessage("Lecture automatique"),
    "pages_settings_tag_player_control_auto_play_description":
        MessageLookupByLibrary.simpleMessage(
          "Reprendre la lecture au démarrage",
        ),
    "pages_settings_tag_player_control_quick_play":
        MessageLookupByLibrary.simpleMessage("Lecture rapide"),
    "pages_settings_tag_player_control_quick_play_description":
        MessageLookupByLibrary.simpleMessage("Lire directement au toucher"),
    "pages_settings_tag_player_control_quick_playlist_replace":
        MessageLookupByLibrary.simpleMessage("Remplacement rapide de playlist"),
    "pages_settings_tag_player_control_quick_playlist_replace_description":
        MessageLookupByLibrary.simpleMessage("Ignorer la confirmation de file"),
    "pages_settings_tag_player_control_save_progress":
        MessageLookupByLibrary.simpleMessage("Enregistrer la progression"),
    "pages_settings_tag_player_control_save_progress_description":
        MessageLookupByLibrary.simpleMessage(
          "Restaurer la position au démarrage",
        ),
    "pages_settings_tag_search": MessageLookupByLibrary.simpleMessage(
      "Recherche",
    ),
    "pages_settings_tag_search_local_history":
        MessageLookupByLibrary.simpleMessage("Historique de recherche local"),
    "pages_settings_tag_search_local_history_limit":
        MessageLookupByLibrary.simpleMessage("Limite de l\'historique"),
    "pages_settings_tag_search_local_history_limit_now":
        MessageLookupByLibrary.simpleMessage("Limite actuelle"),
    "pages_settings_tag_search_suggest": MessageLookupByLibrary.simpleMessage(
      "Suggestions de recherche",
    ),
    "pages_settings_tag_search_suggest_hint":
        MessageLookupByLibrary.simpleMessage(
          "Afficher des suggestions lors de la saisie",
        ),
    "pages_settings_tag_search_suggest_title":
        MessageLookupByLibrary.simpleMessage(
          "Afficher les suggestions de recherche",
        ),
    "pages_settings_tag_security": MessageLookupByLibrary.simpleMessage(
      "Sécurité",
    ),
    "pages_settings_tag_security_biometrics":
        MessageLookupByLibrary.simpleMessage("Biométrie"),
    "pages_settings_tag_security_biometrics_windows_inapplicable":
        MessageLookupByLibrary.simpleMessage("Non applicable sur Windows"),
    "pages_settings_tag_security_hide_in_task":
        MessageLookupByLibrary.simpleMessage("Flouter en multitâche"),
    "pages_settings_tag_security_lock": MessageLookupByLibrary.simpleMessage(
      "Verrouillage",
    ),
    "pages_settings_tag_security_lock_delay":
        MessageLookupByLibrary.simpleMessage("Délai de verrouillage"),
    "pages_settings_tag_security_lock_delay_custom_input":
        MessageLookupByLibrary.simpleMessage("Saisir les minutes"),
    "pages_settings_tag_security_lock_delay_everytime":
        MessageLookupByLibrary.simpleMessage("À chaque changement"),
    "pages_tag_discover": MessageLookupByLibrary.simpleMessage("Découvrir"),
    "pages_tag_library": MessageLookupByLibrary.simpleMessage("Bibliothèque"),
    "pages_tag_settings": MessageLookupByLibrary.simpleMessage("Paramètres"),
    "play_control_mode_loop": MessageLookupByLibrary.simpleMessage(
      "Répéter la liste",
    ),
    "play_control_mode_random_continue": MessageLookupByLibrary.simpleMessage(
      "Recommander le suivant",
    ),
    "play_control_mode_sequence": MessageLookupByLibrary.simpleMessage(
      "Lecture séquentielle",
    ),
    "play_control_mode_shuffle": MessageLookupByLibrary.simpleMessage(
      "Aléatoire",
    ),
    "play_control_mode_single": MessageLookupByLibrary.simpleMessage(
      "Répéter le titre",
    ),
    "play_control_mode_timer_stop": MessageLookupByLibrary.simpleMessage(
      "Minuterie d\'arrêt",
    ),
    "play_control_next": MessageLookupByLibrary.simpleMessage("Suivant"),
    "play_control_pause": MessageLookupByLibrary.simpleMessage("Pause"),
    "play_control_previous": MessageLookupByLibrary.simpleMessage("Précédent"),
    "play_control_resume": MessageLookupByLibrary.simpleMessage("Reprendre"),
    "play_control_stop": MessageLookupByLibrary.simpleMessage("Arrêter"),
    "player_confirm_cancel_timer": MessageLookupByLibrary.simpleMessage(
      "Annuler le minuteur ?",
    ),
    "sb_about": MessageLookupByLibrary.simpleMessage(
      "À propos de SponsorBlock",
    ),
    "sb_advanced_section": MessageLookupByLibrary.simpleMessage("Avancé"),
    "sb_categories_section": MessageLookupByLibrary.simpleMessage(
      "Catégories et actions",
    ),
    "sb_category_update_failed": MessageLookupByLibrary.simpleMessage(
      "Échec de la mise à jour",
    ),
    "sb_category_updated": MessageLookupByLibrary.simpleMessage(
      "Catégorie mise à jour",
    ),
    "sb_change_category": MessageLookupByLibrary.simpleMessage(
      "Changer de catégorie",
    ),
    "sb_choose_action": MessageLookupByLibrary.simpleMessage(
      "Choisir une action",
    ),
    "sb_downvote": MessageLookupByLibrary.simpleMessage("Contre"),
    "sb_enable": MessageLookupByLibrary.simpleMessage("Activer SponsorBlock"),
    "sb_enable_desc": MessageLookupByLibrary.simpleMessage(
      "Ignorer sponsors et génériques",
    ),
    "sb_input_seconds": MessageLookupByLibrary.simpleMessage("Secondes"),
    "sb_jump_to_segment": MessageLookupByLibrary.simpleMessage(
      "Aller au segment",
    ),
    "sb_min_duration": MessageLookupByLibrary.simpleMessage("Durée minimale"),
    "sb_min_duration_desc": MessageLookupByLibrary.simpleMessage(
      "Ignorer les segments plus courts",
    ),
    "sb_no_segments": MessageLookupByLibrary.simpleMessage(
      "Aucun segment pour cette piste",
    ),
    "sb_not_generated": MessageLookupByLibrary.simpleMessage("Non généré"),
    "sb_random": MessageLookupByLibrary.simpleMessage("Aléatoire"),
    "sb_reset_categories": MessageLookupByLibrary.simpleMessage(
      "Réinitialiser les catégories",
    ),
    "sb_reset_categories_done": MessageLookupByLibrary.simpleMessage(
      "Paramètres par défaut restaurés",
    ),
    "sb_segment_info": MessageLookupByLibrary.simpleMessage(
      "Infos des segments",
    ),
    "sb_select_new_category": MessageLookupByLibrary.simpleMessage(
      "Nouvelle catégorie",
    ),
    "sb_server_status": MessageLookupByLibrary.simpleMessage("État du serveur"),
    "sb_server_status_desc": MessageLookupByLibrary.simpleMessage(
      "Appuyer pour tester la connexion",
    ),
    "sb_server_url": MessageLookupByLibrary.simpleMessage("URL du serveur"),
    "sb_set_color_title": m10,
    "sb_settings": MessageLookupByLibrary.simpleMessage(
      "Paramètres SponsorBlock",
    ),
    "sb_settings_desc": MessageLookupByLibrary.simpleMessage(
      "Règles, catégories et couleurs",
    ),
    "sb_show_skip_toast": MessageLookupByLibrary.simpleMessage(
      "Afficher l\'avis de saut",
    ),
    "sb_show_skip_toast_desc": MessageLookupByLibrary.simpleMessage(
      "Notification lors du saut",
    ),
    "sb_skip_prompt": m11,
    "sb_skip_segment": MessageLookupByLibrary.simpleMessage(
      "Ignorer le segment",
    ),
    "sb_status_checking": MessageLookupByLibrary.simpleMessage(
      "Vérification...",
    ),
    "sb_status_error": MessageLookupByLibrary.simpleMessage("Erreur"),
    "sb_status_ok": MessageLookupByLibrary.simpleMessage("En ligne"),
    "sb_title": MessageLookupByLibrary.simpleMessage("Bilibili SponsorBlock"),
    "sb_track_skip_count": MessageLookupByLibrary.simpleMessage(
      "Suivi des sauts",
    ),
    "sb_track_skip_count_desc": MessageLookupByLibrary.simpleMessage(
      "Envoyer le compteur au serveur",
    ),
    "sb_upvote": MessageLookupByLibrary.simpleMessage("Pour"),
    "sb_user_id": MessageLookupByLibrary.simpleMessage("ID utilisateur"),
    "sb_user_id_hint": MessageLookupByLibrary.simpleMessage(
      "Au moins 30 caractères",
    ),
    "sb_user_id_min_error": MessageLookupByLibrary.simpleMessage(
      "L\'ID doit faire au moins 30 caractères",
    ),
    "sb_user_stats": MessageLookupByLibrary.simpleMessage(
      "Contributions et stats",
    ),
    "sb_user_stats_loading": MessageLookupByLibrary.simpleMessage(
      "Chargement...",
    ),
    "sb_user_stats_tap": MessageLookupByLibrary.simpleMessage(
      "Appuyer pour charger",
    ),
    "sb_vote_failed": MessageLookupByLibrary.simpleMessage("Échec du vote"),
    "sb_vote_success": MessageLookupByLibrary.simpleMessage("Vote enregistré"),
    "sb_vote_title": m12,
    "sheet_option_append_to_end": MessageLookupByLibrary.simpleMessage(
      "Ajouter à la fin",
    ),
    "sheet_option_insert_after": MessageLookupByLibrary.simpleMessage(
      "Insérer après le titre actuel",
    ),
    "sheet_option_insert_after_and_play": MessageLookupByLibrary.simpleMessage(
      "Insérer après le titre actuel et lire",
    ),
    "sheet_option_replace_by_single_song": MessageLookupByLibrary.simpleMessage(
      "Remplacer la playlist par ce titre",
    ),
    "sheet_option_replace_play_list_by_song_list":
        MessageLookupByLibrary.simpleMessage(
          "Remplacer la playlist par cette liste et lire",
        ),
    "subtitle_none_available": MessageLookupByLibrary.simpleMessage(
      "Aucun sous-titre disponible",
    ),
    "subtitle_switch_title": MessageLookupByLibrary.simpleMessage(
      "Changer les sous-titres",
    ),
    "subtitle_type_ai": MessageLookupByLibrary.simpleMessage("AI"),
    "subtitle_type_ai_summary": MessageLookupByLibrary.simpleMessage(
      "Résumé AI",
    ),
    "subtitle_type_manual": MessageLookupByLibrary.simpleMessage("Manuel"),
    "time_day": MessageLookupByLibrary.simpleMessage("jour"),
    "time_hour": MessageLookupByLibrary.simpleMessage("h"),
    "time_minute": MessageLookupByLibrary.simpleMessage("min"),
    "time_second": MessageLookupByLibrary.simpleMessage("sec"),
    "util_audio_quality_dolby": MessageLookupByLibrary.simpleMessage(
      "Dolby Atmos",
    ),
    "util_audio_quality_dolby_detail": MessageLookupByLibrary.simpleMessage(
      "Dolby Atmos (Premium)",
    ),
    "util_audio_quality_high": MessageLookupByLibrary.simpleMessage("Élevée"),
    "util_audio_quality_high_detail": MessageLookupByLibrary.simpleMessage(
      "Élevée (192k)",
    ),
    "util_audio_quality_hires": MessageLookupByLibrary.simpleMessage("Hi-Res"),
    "util_audio_quality_hires_detail": MessageLookupByLibrary.simpleMessage(
      "Hi-Res (Premium)",
    ),
    "util_audio_quality_low": MessageLookupByLibrary.simpleMessage("Basse"),
    "util_audio_quality_low_detail": MessageLookupByLibrary.simpleMessage(
      "Basse (64k)",
    ),
    "util_audio_quality_middle": MessageLookupByLibrary.simpleMessage(
      "Standard",
    ),
    "util_audio_quality_middle_detail": MessageLookupByLibrary.simpleMessage(
      "Standard (132K)",
    ),
    "util_scheme_launch_fail": MessageLookupByLibrary.simpleMessage(
      "Impossible d\'ouvrir le lien",
    ),
    "util_update_already_newest": MessageLookupByLibrary.simpleMessage(
      "Vous disposez déjà de la dernière version",
    ),
    "util_update_checking": MessageLookupByLibrary.simpleMessage(
      "Recherche de mises à jour...",
    ),
    "video_detail_added_to_queue_count": m13,
    "video_detail_download_all_confirm": m14,
    "video_detail_download_all_parts": MessageLookupByLibrary.simpleMessage(
      "Tout télécharger (parties)",
    ),
    "video_detail_download_all_tracks": MessageLookupByLibrary.simpleMessage(
      "Tout télécharger",
    ),
    "video_detail_download_parts_title": m15,
    "video_detail_download_selected_count": m16,
    "video_detail_select_parts_hint": MessageLookupByLibrary.simpleMessage(
      "Sélectionner des parties",
    ),
    "weight_login_cookie": MessageLookupByLibrary.simpleMessage(
      "Connexion par Cookie",
    ),
    "weight_login_cookie_hint": MessageLookupByLibrary.simpleMessage(
      "Copiez la chaîne de Cookie complète depuis votre navigateur et collez-la ci-dessous.",
    ),
    "weight_login_cookie_tips": MessageLookupByLibrary.simpleMessage(
      "Cookie manuel",
    ),
    "weight_login_logout": MessageLookupByLibrary.simpleMessage("Déconnexion"),
    "weight_login_manual_confirm": MessageLookupByLibrary.simpleMessage(
      "Confirmer la connexion",
    ),
    "weight_login_over": MessageLookupByLibrary.simpleMessage(
      "Connecté, bonne écoute !",
    ),
    "weight_login_qr_expired": MessageLookupByLibrary.simpleMessage(
      "QR code expiré",
    ),
    "weight_login_refresh_qr": MessageLookupByLibrary.simpleMessage(
      "Actualiser le QR code",
    ),
    "weight_login_scan_confirm": MessageLookupByLibrary.simpleMessage(
      "Scanné, veuillez confirmer sur votre téléphone",
    ),
    "weight_login_scan_qr": MessageLookupByLibrary.simpleMessage(
      "Scanner le QR code",
    ),
    "weight_login_screenshoot_to_qr_hint": MessageLookupByLibrary.simpleMessage(
      "Faites une capture d\'écran et scannez avec l\'application Bilibili",
    ),
    "weight_login_web_httponly_warning": MessageLookupByLibrary.simpleMessage(
      "Connexion vérifiée, mais impossible de récupérer les Cookies complets. Veuillez utiliser la connexion par Cookie ou par QR code.",
    ),
    "weight_login_web_login": MessageLookupByLibrary.simpleMessage(
      "Connexion Web",
    ),
    "weight_login_web_login_button": MessageLookupByLibrary.simpleMessage(
      "Cliquer pour se connecter",
    ),
    "weight_login_web_login_hint": MessageLookupByLibrary.simpleMessage(
      "Cliquez sur le bouton pour ouvrir la page web de connexion",
    ),
    "weight_login_web_no_cookie": MessageLookupByLibrary.simpleMessage(
      "Aucun Cookie trouvé, veuillez vérifier que vous êtes bien connecté",
    ),
    "weight_login_web_no_login_info": MessageLookupByLibrary.simpleMessage(
      "Aucune information de connexion trouvée, veuillez vérifier que vous êtes bien connecté",
    ),
    "weight_login_web_not_supported": MessageLookupByLibrary.simpleMessage(
      "La connexion Web n\'est pas prise en charge sur cette plateforme",
    ),
    "weight_login_welcome_back": MessageLookupByLibrary.simpleMessage(
      "Bon retour",
    ),
    "weight_play_control_label_switch_paly_mode":
        MessageLookupByLibrary.simpleMessage("Changer de mode de lecture"),
    "weight_play_list_label_confirm_clean_message":
        MessageLookupByLibrary.simpleMessage("Vider la playlist actuelle ?"),
    "weight_play_list_label_confirm_clean_playlist_title":
        MessageLookupByLibrary.simpleMessage("Vider la playlist"),
    "weight_play_list_label_name": MessageLookupByLibrary.simpleMessage(
      "Playlist",
    ),
    "weight_player_audio_quilty_default": MessageLookupByLibrary.simpleMessage(
      "Qualité par défaut",
    ),
    "weight_player_audio_quilty_for_this": MessageLookupByLibrary.simpleMessage(
      "Disponible",
    ),
    "weight_player_audio_quilty_for_this_message":
        MessageLookupByLibrary.simpleMessage(
          "La qualité dépend du compte et de la source.",
        ),
    "weight_player_audio_quilty_for_this_using":
        MessageLookupByLibrary.simpleMessage("Actuelle"),
    "weight_player_audio_quilty_no_available":
        MessageLookupByLibrary.simpleMessage(
          "Aucune information de qualité disponible",
        ),
    "weight_player_loading_danmuku": MessageLookupByLibrary.simpleMessage(
      "Chargement des Danmaku...",
    ),
    "weight_player_no_danmuku": MessageLookupByLibrary.simpleMessage(
      "Aucun Danmaku",
    ),
    "weight_player_no_user_fetched": MessageLookupByLibrary.simpleMessage(
      "Impossible de récupérer les infos de l\'utilisateur",
    ),
    "weight_player_no_video_fetched": MessageLookupByLibrary.simpleMessage(
      "Impossible de récupérer les infos de la vidéo",
    ),
    "weight_player_saved_as_local": MessageLookupByLibrary.simpleMessage(
      "Enregistré comme playlist locale",
    ),
    "weight_player_saved_as_local_playlist":
        MessageLookupByLibrary.simpleMessage(
          "Enregistrer comme playlist locale",
        ),
    "weight_player_select_speed": MessageLookupByLibrary.simpleMessage(
      "Choisir la vitesse",
    ),
    "weight_player_stop_timer": MessageLookupByLibrary.simpleMessage(
      "Désactiver la minuterie",
    ),
    "weight_player_timer_custom": MessageLookupByLibrary.simpleMessage(
      "Minuterie personnalisée",
    ),
    "weight_player_timer_discount_stop": MessageLookupByLibrary.simpleMessage(
      "Compte à rebours",
    ),
    "weight_player_timer_over_at": MessageLookupByLibrary.simpleMessage(
      "(À la fin)",
    ),
    "weight_player_timer_over_discount": MessageLookupByLibrary.simpleMessage(
      "Arrêt dans",
    ),
    "weight_player_timer_select_time": MessageLookupByLibrary.simpleMessage(
      "Choisir l\'heure",
    ),
    "weight_player_timer_stop_at": MessageLookupByLibrary.simpleMessage(
      "Arrêt à",
    ),
    "weight_player_timer_stop_at_end": MessageLookupByLibrary.simpleMessage(
      "Arrêter après ce titre",
    ),
    "weight_player_timer_stop_at_end_message":
        MessageLookupByLibrary.simpleMessage(
          "Arrêter la lecture à la fin du titre actuel",
        ),
    "weight_player_timer_timestamp_stop": MessageLookupByLibrary.simpleMessage(
      "Heure précise",
    ),
    "weight_search_label_confirm_clean_history_message":
        MessageLookupByLibrary.simpleMessage("Effacer l\'historique ?"),
    "weight_search_label_serach_history": MessageLookupByLibrary.simpleMessage(
      "Historique de recherche",
    ),
    "weight_song_list_add_to_list": MessageLookupByLibrary.simpleMessage(
      "Ajouter à la playlist",
    ),
    "weight_song_list_add_to_local": MessageLookupByLibrary.simpleMessage(
      "Ajouter à une playlist locale",
    ),
    "weight_song_list_added_to_list": MessageLookupByLibrary.simpleMessage(
      "Ajouté à la playlist",
    ),
    "weight_song_list_new_list": MessageLookupByLibrary.simpleMessage(
      "Nouvelle playlist",
    ),
    "weight_song_list_rename_add": MessageLookupByLibrary.simpleMessage(
      "Renommer localement",
    ),
    "weight_update_from": MessageLookupByLibrary.simpleMessage("Depuis"),
    "weight_update_ignore_this_version": MessageLookupByLibrary.simpleMessage(
      "Ignorer cette version",
    ),
    "weight_update_ignore_this_version_message":
        MessageLookupByLibrary.simpleMessage(
          "Ignorer la mise à jour vers cette version ?",
        ),
    "weight_update_new_version_found": MessageLookupByLibrary.simpleMessage(
      "Nouvelle version disponible",
    ),
    "weight_update_release_version": MessageLookupByLibrary.simpleMessage(
      "Version finale",
    ),
    "weight_update_test_version": MessageLookupByLibrary.simpleMessage("Bêta"),
    "weight_user_space_annual_vip": MessageLookupByLibrary.simpleMessage(
      "Premium annuel",
    ),
    "weight_user_space_created_favourite_folder":
        MessageLookupByLibrary.simpleMessage("Favoris créés"),
    "weight_user_space_logout_conntent": MessageLookupByLibrary.simpleMessage(
      "Voulez-vous vraiment vous déconnecter ?",
    ),
    "weight_user_space_logout_title": MessageLookupByLibrary.simpleMessage(
      "Déconnexion",
    ),
    "weight_user_space_most_play": MessageLookupByLibrary.simpleMessage(
      "Plus écoutés",
    ),
    "weight_user_space_newest": MessageLookupByLibrary.simpleMessage(
      "Plus récents",
    ),
    "weight_user_space_no_favourite_folder":
        MessageLookupByLibrary.simpleMessage("Aucun favori"),
    "weight_user_space_no_public_connection":
        MessageLookupByLibrary.simpleMessage("Aucune collection publique"),
    "weight_user_space_normal": MessageLookupByLibrary.simpleMessage(
      "Utilisateur",
    ),
    "weight_user_space_subscribe_favourite_folder":
        MessageLookupByLibrary.simpleMessage("Favoris et collections suivis"),
    "weight_user_space_vip": MessageLookupByLibrary.simpleMessage("Premium"),
    "weight_video_detail_added_to_download_queue":
        MessageLookupByLibrary.simpleMessage(
          "Ajouté à la file de téléchargement",
        ),
    "weight_video_detail_cannot_load_detail":
        MessageLookupByLibrary.simpleMessage(
          "Impossible de charger les détails de la vidéo",
        ),
    "weight_video_detail_contants": MessageLookupByLibrary.simpleMessage(
      "éléments",
    ),
    "weight_video_detail_download_confirm_message":
        MessageLookupByLibrary.simpleMessage("Télécharger ce titre ?"),
    "weight_video_detail_download_downloaded":
        MessageLookupByLibrary.simpleMessage("Téléchargé"),
    "weight_video_detail_enable_auto_continue_message":
        MessageLookupByLibrary.simpleMessage(
          "Charger les recommandations au changement (désactive la boucle).",
        ),
    "weight_video_detail_enable_auto_continue_title":
        MessageLookupByLibrary.simpleMessage(
          "Activer « Recommander le suivant »",
        ),
    "weight_video_detail_more_comments": MessageLookupByLibrary.simpleMessage(
      "Plus de réponses >",
    ),
    "weight_video_detail_please_login_first":
        MessageLookupByLibrary.simpleMessage(
          "Veuillez d\'abord vous connecter",
        ),
    "weight_video_detail_replace_by_this_collection_recommend_alert":
        MessageLookupByLibrary.simpleMessage(
          "\n\nRemarque : « Recommander le suivant » est activé. La lecture de la collection sera interrompue. Désactivez « Recommander le suivant » pour lire la collection en entier.",
        ),
    "weight_video_detail_replace_by_this_collection_title":
        MessageLookupByLibrary.simpleMessage(
          "Remplacer la playlist par cette collection ?",
        ),
  };
}
