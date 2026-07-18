import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';

const Duration kHoldDuration = Duration(milliseconds: 1000);
const double kRingDiameter = 120.0;
const double kRingStrokeWidth = 10.0;
const double kRingRadius = kRingDiameter / 2;
const double kRingLeftOffset = kRingRadius;
const double kRingTopOffset = kRingRadius;

const Color kRingTrackColor = Color(0x6EFFFFFF);
const Color kRingProgressColor = Color(0xFF11518C);
const Color kRingBorderColor = Color(0xFF3D7FBF);
const Color kRingSurfaceColor = Color(0xFFE9F2FB);
const Color kRingIconColor = Color(0xFF2A6CAB);

const List<String> kPressSquishAssets = [
  'Bing_Bong_audio/Au1.wav',
  'Bing_Bong_audio/Au2.wav',
  'Bing_Bong_audio/Au3.wav',
];

const String kLocalizationAssetPath =
    'assets/localization/localization-bing_bong.json';
const String kDefaultLanguage = 'Español (LatAm)';
const String kAppTitle = 'Bing Bong';
const String kSettingsTitle = 'Configuraciones';
const String kSoundboardTitle = 'Soundboard';
const String kSoundboardDescription =
    'Elige cualquier sonido para reproducirlo al instante.';
const String kLanguageLabel = 'Idioma';
const String kLoadingLocalizationLabel = 'Cargando localización...';
const String kCloseButtonLabel = 'Cerrar';
const String kPlayButtonLabel = 'Reproducir';
const String kNoAnswersAvailableLabel = 'No hay sonidos disponibles.';
const String kNoFilteredAnswersLabel = 'No hay sonidos en este filtro.';
const String kNoActiveCategoriesLabel =
    'Activa al menos una categoria de respuestas.';

enum BingBongCategory { positiva, negativa, incierta, irrelevante }

enum SoundboardCategoryFilter { all, positiva, negativa, incierta, irrelevante }

extension BingBongCategoryLabel on BingBongCategory {
  String get label {
    switch (this) {
      case BingBongCategory.positiva:
        return 'Positivas';
      case BingBongCategory.negativa:
        return 'Negativas';
      case BingBongCategory.incierta:
        return 'Inciertas';
      case BingBongCategory.irrelevante:
        return 'Irrelevantes';
    }
  }
}

class BingBongAnswer {
  const BingBongAnswer({
    required this.name,
    required this.text,
    required this.localizationKey,
    required this.assetPath,
    required this.category,
  });

  final String name;
  final String text;
  final String localizationKey;
  final String assetPath;
  final BingBongCategory category;
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with TickerProviderStateMixin {
  final math.Random _random = math.Random();
  final Map<String, Map<String, String>> _localizedMessages = {};
  final List<String> _availableLanguages = [];
  SoundboardCategoryFilter _soundboardFilter = SoundboardCategoryFilter.all;

  final List<BingBongAnswer> _answers = const [
    BingBongAnswer(
      name: 'AskFriends',
      text: '¡deberías pedir ayuda a tus amigos!',
      localizationKey: 'BB_AskYourFriends',
      assetPath: 'Bing_Bong_audio/lines/AskFriends.wav',
      category: BingBongCategory.incierta,
    ),
    BingBongAnswer(
      name: 'DefNot',
      text: 'n-no, claro que no...',
      localizationKey: 'BB_DefinitelyNot',
      assetPath: 'Bing_Bong_audio/lines/DefNot.wav',
      category: BingBongCategory.negativa,
    ),
    BingBongAnswer(
      name: 'DontDoIt',
      text: 'no lo hagas...',
      localizationKey: 'BB_DontDoIt',
      assetPath: 'Bing_Bong_audio/lines/DontDoIt.wav',
      category: BingBongCategory.negativa,
    ),
    BingBongAnswer(
      name: 'IDunno',
      text: 'no sabo',
      localizationKey: 'BB_IDunno',
      assetPath: 'Bing_Bong_audio/lines/IDunno.wav',
      category: BingBongCategory.incierta,
    ),
    BingBongAnswer(
      name: 'IfYouWanna',
      text: 'si te parece buena idea...',
      localizationKey: 'BB_IfYouWanna',
      assetPath: 'Bing_Bong_audio/lines/IfYouWanna.wav',
      category: BingBongCategory.positiva,
    ),
    BingBongAnswer(
      name: 'IGuess',
      text: 'supongo que sí...',
      localizationKey: 'BB_IGuessSo',
      assetPath: 'Bing_Bong_audio/lines/IGuess.wav',
      category: BingBongCategory.incierta,
    ),
    BingBongAnswer(
      name: 'ImBingBong',
      text: 'soy bing bong',
      localizationKey: 'BB_ImBingBong',
      assetPath: 'Bing_Bong_audio/lines/ImBingBong.wav',
      category: BingBongCategory.irrelevante,
    ),
    BingBongAnswer(
      name: 'IThinkItsFine',
      text: 'no pasa nada...',
      localizationKey: 'BB_Fine',
      assetPath: 'Bing_Bong_audio/lines/IThinkItsFine.wav',
      category: BingBongCategory.positiva,
    ),
    BingBongAnswer(
      name: 'IThinkThatsABadIdea',
      text: 'creo que es mala idea...',
      localizationKey: 'BB_BadIdea',
      assetPath: 'Bing_Bong_audio/lines/IThinkThatsABadIdea.wav',
      category: BingBongCategory.negativa,
    ),
    BingBongAnswer(
      name: 'Maybe',
      text: 'depende...',
      localizationKey: 'BB_Maybe',
      assetPath: 'Bing_Bong_audio/lines/Maybe.wav',
      category: BingBongCategory.incierta,
    ),
    BingBongAnswer(
      name: 'MissesWife',
      text: 'extraño a mi esposa',
      localizationKey: 'BB_IMissMyWife',
      assetPath: 'Bing_Bong_audio/lines/MissesWife.wav',
      category: BingBongCategory.irrelevante,
    ),
    BingBongAnswer(
      name: 'Nah',
      text: 'nah...',
      localizationKey: 'BB_Nah',
      assetPath: 'Bing_Bong_audio/lines/Nah.wav',
      category: BingBongCategory.negativa,
    ),
    BingBongAnswer(
      name: 'NOLong',
      text: '¡¡NO!!!',
      localizationKey: 'BB_INTENSENO',
      assetPath: 'Bing_Bong_audio/lines/NOLong.wav',
      category: BingBongCategory.negativa,
    ),
    BingBongAnswer(
      name: 'NoNoNo',
      text: 'no no no no no',
      localizationKey: 'BB_NoNoNo',
      assetPath: 'Bing_Bong_audio/lines/NoNoNo.wav',
      category: BingBongCategory.negativa,
    ),
    BingBongAnswer(
      name: 'NoShort',
      text: 'no.',
      localizationKey: 'BB_No',
      assetPath: 'Bing_Bong_audio/lines/NoShort.wav',
      category: BingBongCategory.negativa,
    ),
    BingBongAnswer(
      name: 'NotComfortable',
      text: 'no me siento cómodo con la pregunta...',
      localizationKey: 'BB_NotComfortable',
      assetPath: 'Bing_Bong_audio/lines/NotComfortable.wav',
      category: BingBongCategory.incierta,
    ),
    BingBongAnswer(
      name: 'NotSure',
      text: 'no... no estoy esguro...',
      localizationKey: 'BB_ImNotSure',
      assetPath: 'Bing_Bong_audio/lines/NotSure.wav',
      category: BingBongCategory.incierta,
    ),
    BingBongAnswer(
      name: 'NuhUh',
      text: 'no lo creo...',
      localizationKey: 'BB_NuhUh',
      assetPath: 'Bing_Bong_audio/lines/NuhUh.wav',
      category: BingBongCategory.negativa,
    ),
    BingBongAnswer(
      name: 'OK',
      text: 'ok...',
      localizationKey: 'BB_Okay',
      assetPath: 'Bing_Bong_audio/lines/OK.wav',
      category: BingBongCategory.positiva,
    ),
    BingBongAnswer(
      name: 'PleaseDont',
      text: 'n...no, por favor...',
      localizationKey: 'BB_PleaseDont',
      assetPath: 'Bing_Bong_audio/lines/PleaseDont.wav',
      category: BingBongCategory.negativa,
    ),
    BingBongAnswer(
      name: 'Sure',
      text: 'c...claro',
      localizationKey: 'BB_Sure',
      assetPath: 'Bing_Bong_audio/lines/Sure.wav',
      category: BingBongCategory.positiva,
    ),
    BingBongAnswer(
      name: 'TakeMeWith',
      text: 'si digo que sí, ¿me llevarás contigo?',
      localizationKey: 'BB_IfISayYes',
      assetPath: 'Bing_Bong_audio/lines/TakeMeWith.wav',
      category: BingBongCategory.incierta,
    ),
    BingBongAnswer(
      name: 'UHHH',
      text: 'eh... ehhhhh...',
      localizationKey: 'BB_Uh',
      assetPath: 'Bing_Bong_audio/lines/UHHH.wav',
      category: BingBongCategory.incierta,
    ),
    BingBongAnswer(
      name: 'Y..Yeah',
      text: 's...sí...',
      localizationKey: 'BB_Yeah',
      assetPath: 'Bing_Bong_audio/lines/Y..Yeah.wav',
      category: BingBongCategory.positiva,
    ),
    BingBongAnswer(
      name: 'YeahDef',
      text: 's-sí, ¡claro que sí!',
      localizationKey: 'BB_Definitely',
      assetPath: 'Bing_Bong_audio/lines/YeahDef.wav',
      category: BingBongCategory.positiva,
    ),
    BingBongAnswer(
      name: 'Yes',
      text: '¡sí!',
      localizationKey: 'BB_Yes',
      assetPath: 'Bing_Bong_audio/lines/Yes.wav',
      category: BingBongCategory.positiva,
    ),
  ];

  final AudioPlayer _answerPlayer = AudioPlayer();
  final AudioPlayer _squishPlayer = AudioPlayer();

  late final AnimationController _holdController;
  late final AnimationController _characterPulseController;

  bool _isHolding = false;
  bool _soundEnabled = true;
  bool _hapticsEnabled = true;
  bool _allCapsResponse = false;
  bool _positiveCategoryEnabled = true;
  bool _negativeCategoryEnabled = true;
  bool _uncertainCategoryEnabled = true;
  bool _irrelevantCategoryEnabled = true;
  String _selectedLanguage = kDefaultLanguage;
  bool _localizationLoaded = false;

  Offset _pressPosition = Offset.zero;
  int _currentAnswerIndex = 0;

  Future<void> _loadLocalization() async {
    try {
      final rawJson = await rootBundle.loadString(kLocalizationAssetPath);
      final decoded = jsonDecode(rawJson);
      final languageOrder = <String>[];
      final localizedMessages = <String, Map<String, String>>{};

      for (final entry in decoded as List<dynamic>) {
        final map = Map<String, dynamic>.from(entry as Map);
        final code = map['CURRENT_LANGUAGE'] as String?;
        if (code == null || code.isEmpty) {
          continue;
        }

        final translations = <String, String>{};
        map.forEach((key, value) {
          if (key != 'CURRENT_LANGUAGE' &&
              key != 'ENDLINE' &&
              value is String &&
              value.trim().isNotEmpty) {
            translations[key] = value;
            if (!languageOrder.contains(key)) {
              languageOrder.add(key);
            }
          }
        });

        localizedMessages[code] = translations;
      }

      setState(() {
        _localizedMessages
          ..clear()
          ..addAll(localizedMessages);
        _availableLanguages
          ..clear()
          ..addAll(languageOrder);
        if (!_availableLanguages.contains(_selectedLanguage) &&
            _availableLanguages.isNotEmpty) {
          _selectedLanguage = _availableLanguages.first;
        }
        _localizationLoaded = true;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _localizationLoaded = false;
        });
      }
    }
  }

  String _localizedTextFor(BingBongAnswer answer) {
    final localized =
        _localizedMessages[answer.localizationKey]?[_selectedLanguage];
    if (localized != null && localized.trim().isNotEmpty) {
      return localized;
    }

    final english = _localizedMessages[answer.localizationKey]?['English'];
    if (english != null && english.trim().isNotEmpty) {
      return english;
    }

    final spanish =
        _localizedMessages[answer.localizationKey]?['Español (LatAm)'];
    if (spanish != null && spanish.trim().isNotEmpty) {
      return spanish;
    }

    return answer.text;
  }

  List<BingBongAnswer> get _enabledAnswers {
    return _answers
        .where((answer) {
          switch (answer.category) {
            case BingBongCategory.positiva:
              return _positiveCategoryEnabled;
            case BingBongCategory.negativa:
              return _negativeCategoryEnabled;
            case BingBongCategory.incierta:
              return _uncertainCategoryEnabled;
            case BingBongCategory.irrelevante:
              return _irrelevantCategoryEnabled;
          }
        })
        .toList(growable: false);
  }

  List<BingBongAnswer> get _soundboardVisibleAnswers {
    return _answers
        .where((answer) {
          switch (_soundboardFilter) {
            case SoundboardCategoryFilter.all:
              return true;
            case SoundboardCategoryFilter.positiva:
              return answer.category == BingBongCategory.positiva;
            case SoundboardCategoryFilter.negativa:
              return answer.category == BingBongCategory.negativa;
            case SoundboardCategoryFilter.incierta:
              return answer.category == BingBongCategory.incierta;
            case SoundboardCategoryFilter.irrelevante:
              return answer.category == BingBongCategory.irrelevante;
          }
        })
        .toList(growable: false);
  }

  void _setCategoryEnabled(BingBongCategory category, bool value) {
    setState(() {
      switch (category) {
        case BingBongCategory.positiva:
          _positiveCategoryEnabled = value;
          break;
        case BingBongCategory.negativa:
          _negativeCategoryEnabled = value;
          break;
        case BingBongCategory.incierta:
          _uncertainCategoryEnabled = value;
          break;
        case BingBongCategory.irrelevante:
          _irrelevantCategoryEnabled = value;
          break;
      }
    });
  }

  Future<void> _playAnswerAudio(BingBongAnswer answer) async {
    if (!_soundEnabled) {
      return;
    }

    try {
      await _squishPlayer.stop();
      await _answerPlayer.stop();
      await _answerPlayer.play(AssetSource(answer.assetPath));
    } catch (_) {
      if (_hapticsEnabled) {
        HapticFeedback.selectionClick();
      }
    }
  }

  Future<void> _showSoundboardDialog() async {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: kSoundboardTitle,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, animation, secondaryAnimation) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: StatefulBuilder(
              builder: (context, setDialogState) {
                return Container(
                  width: 360,
                  margin: const EdgeInsets.symmetric(horizontal: 18),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7FAFE),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 24,
                        offset: Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              kSoundboardTitle,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF184777),
                              ),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        kSoundboardDescription,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.3,
                          color: Color(0xFF436A8D),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: ToggleButtons(
                          isSelected: [
                            _soundboardFilter == SoundboardCategoryFilter.all,
                            _soundboardFilter ==
                                SoundboardCategoryFilter.positiva,
                            _soundboardFilter ==
                                SoundboardCategoryFilter.negativa,
                            _soundboardFilter ==
                                SoundboardCategoryFilter.incierta,
                            _soundboardFilter ==
                                SoundboardCategoryFilter.irrelevante,
                          ],
                          onPressed: (index) {
                            setState(() {
                              _soundboardFilter = switch (index) {
                                0 => SoundboardCategoryFilter.all,
                                1 => SoundboardCategoryFilter.positiva,
                                2 => SoundboardCategoryFilter.negativa,
                                3 => SoundboardCategoryFilter.incierta,
                                _ => SoundboardCategoryFilter.irrelevante,
                              };
                            });
                            setDialogState(() {});
                          },
                          constraints: const BoxConstraints(
                            minHeight: 34,
                            minWidth: 34,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          selectedColor: const Color(0xFFF7FAFE),
                          fillColor: const Color(0xFF205E98),
                          color: const Color(0xFF205E98),
                          splashColor: const Color(0x1A205E98),
                          children: const [
                            Icon(Icons.apps_rounded, size: 18),
                            Icon(Icons.thumb_up_alt_rounded, size: 18),
                            Icon(Icons.thumb_down_alt_rounded, size: 18),
                            Icon(Icons.help_outline_rounded, size: 18),
                            Icon(Icons.more_horiz_rounded, size: 18),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 520),
                        child: _soundboardVisibleAnswers.isEmpty
                            ? const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(24),
                                  child: Text(kNoFilteredAnswersLabel),
                                ),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                itemCount: _soundboardVisibleAnswers.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (context, index) {
                                  final answer =
                                      _soundboardVisibleAnswers[index];
                                  final previewText = _localizedTextFor(answer);
                                  return InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: () async {
                                      await _playAnswerAudio(answer);
                                      setDialogState(() {});
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: const Color(0xFFD7E4F2),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 44,
                                            height: 44,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE9F2FB),
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                            child: const Icon(
                                              Icons.graphic_eq_rounded,
                                              color: Color(0xFF205E98),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  previewText,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w700,
                                                    color: Color(0xFF184777),
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  '${answer.name} · ${answer.category.label}',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Color(0xFF6183A5),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          TextButton.icon(
                                            onPressed: () async {
                                              await _playAnswerAudio(answer);
                                              setDialogState(() {});
                                            },
                                            icon: const Icon(
                                              Icons.play_arrow_rounded,
                                            ),
                                            label: const Text(kPlayButtonLabel),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  Future<void> _showLanguagePickerDialog(
    VoidCallback refreshSettingsDialog,
  ) async {
    final languages = _availableLanguages.isEmpty
        ? const <String>[kDefaultLanguage, 'English']
        : _availableLanguages;

    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Language',
      barrierColor: Colors.black.withValues(alpha: 0.35),
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (_, animation, secondaryAnimation) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: 320,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF7FAFE),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 24,
                    offset: Offset(0, 14),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Elegir idioma',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF184777),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 420),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          for (final language in languages)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(language),
                              trailing: language == _selectedLanguage
                                  ? const Icon(
                                      Icons.check_rounded,
                                      color: Color(0xFF184777),
                                    )
                                  : null,
                              onTap: () {
                                setState(() {
                                  _selectedLanguage = language;
                                });
                                refreshSettingsDialog();
                                Navigator.of(context).pop();
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.92, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _holdController = AnimationController(vsync: this, duration: kHoldDuration)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && _isHolding) {
          _triggerAnswer();
        }
      });
    _loadLocalization();

    _characterPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
      lowerBound: 0.0,
      upperBound: 1.0,
    );
  }

  @override
  void dispose() {
    _answerPlayer.dispose();
    _squishPlayer.dispose();
    _holdController.dispose();
    _characterPulseController.dispose();
    super.dispose();
  }

  Future<void> _triggerAnswer() async {
    _isHolding = false;
    _holdController.reset();

    final availableAnswers = _enabledAnswers;
    if (availableAnswers.isEmpty) {
      if (_hapticsEnabled) {
        HapticFeedback.lightImpact();
      }
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text(kNoActiveCategoriesLabel)));
      }
      return;
    }

    final selectedAnswer =
        availableAnswers[_random.nextInt(availableAnswers.length)];
    final newIndex = _answers.indexOf(selectedAnswer);

    setState(() {
      _currentAnswerIndex = newIndex;
    });

    if (_hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }

    _characterPulseController
      ..reset()
      ..forward();

    await _playAnswerAudio(selectedAnswer);
  }

  void _startHold(TapDownDetails details) {
    final box = context.findRenderObject() as RenderBox?;
    final localPoint = box != null
        ? box.globalToLocal(details.globalPosition)
        : details.localPosition;

    setState(() {
      _isHolding = true;
      _pressPosition = localPoint;
    });
    if (_soundEnabled) {
      unawaited(_playRandomSquish());
    }
    _holdController
      ..reset()
      ..forward();
  }

  Future<void> _playRandomSquish() async {
    final squishAsset =
        kPressSquishAssets[_random.nextInt(kPressSquishAssets.length)];
    try {
      await _squishPlayer.stop();
      await _squishPlayer.play(AssetSource(squishAsset));
    } catch (_) {
      if (_hapticsEnabled) {
        HapticFeedback.selectionClick();
      }
    }
  }

  void _cancelHold() {
    if (!_isHolding) {
      return;
    }
    setState(() {
      _isHolding = false;
    });
    _holdController.reverse(from: _holdController.value);
  }

  Future<void> _showSettingsDialog() async {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: kSettingsTitle,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, animation, secondaryAnimation) {
        return Align(
          alignment: Alignment.topRight,
          child: Container(
            margin: const EdgeInsets.only(top: 72, right: 16),
            child: Material(
              color: Colors.transparent,
              child: StatefulBuilder(
                builder: (context, setDialogState) {
                  return Container(
                    width: 290,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7FAFE),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 24,
                          offset: Offset(0, 14),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          kSettingsTitle,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF184777),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Categorias de respuestas',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF184777),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.language_rounded,
                            color: Color(0xFF184777),
                          ),
                          title: const Text('Idioma'),
                          subtitle: Text(
                            _localizationLoaded
                                ? _selectedLanguage
                                : kLoadingLocalizationLabel,
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _showLanguagePickerDialog(() {
                            setDialogState(() {});
                          }),
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Positivas'),
                          value: _positiveCategoryEnabled,
                          onChanged: (value) {
                            setDialogState(() {});
                            _setCategoryEnabled(
                              BingBongCategory.positiva,
                              value,
                            );
                          },
                        ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Negativas'),
                          value: _negativeCategoryEnabled,
                          onChanged: (value) {
                            setDialogState(() {});
                            _setCategoryEnabled(
                              BingBongCategory.negativa,
                              value,
                            );
                          },
                        ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Inciertas'),
                          value: _uncertainCategoryEnabled,
                          onChanged: (value) {
                            setDialogState(() {});
                            _setCategoryEnabled(
                              BingBongCategory.incierta,
                              value,
                            );
                          },
                        ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Irrelevantes'),
                          value: _irrelevantCategoryEnabled,
                          onChanged: (value) {
                            setDialogState(() {});
                            _setCategoryEnabled(
                              BingBongCategory.irrelevante,
                              value,
                            );
                          },
                        ),
                        const Divider(height: 20),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Sonido activado'),
                          value: _soundEnabled,
                          onChanged: (value) {
                            setState(() => _soundEnabled = value);
                            setDialogState(() {});
                          },
                        ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Haptics'),
                          value: _hapticsEnabled,
                          onChanged: (value) {
                            setState(() => _hapticsEnabled = value);
                            setDialogState(() {});
                          },
                        ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Respuestas en MAYUS'),
                          value: _allCapsResponse,
                          onChanged: (value) {
                            setState(() => _allCapsResponse = value);
                            setDialogState(() {});
                          },
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF205E98),
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Cerrar'),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.9, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentAnswer = _answers[_currentAnswerIndex];
    final localizedResponseText = _localizedTextFor(currentAnswer);
    final responseText = _allCapsResponse
        ? localizedResponseText.toUpperCase()
        : localizedResponseText;

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: _showSoundboardDialog,
                        icon: const Icon(
                          Icons.graphic_eq_rounded,
                          color: Color(0xFF164A7B),
                          size: 22,
                        ),
                      ),
                      const Expanded(
                        child: Center(
                          child: Text(
                            kAppTitle,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF123F6A),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: _showSettingsDialog,
                        icon: const Icon(
                          Icons.settings_rounded,
                          color: Color(0xFF164A7B),
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedBuilder(
                            animation: _characterPulseController,
                            builder: (context, child) {
                              final t = _characterPulseController.value;
                              final scale =
                                  1 + (0.08 * (1 - (t - 0.5).abs() * 2));
                              return Transform.scale(
                                scale: scale,
                                child: child,
                              );
                            },
                            child: GestureDetector(
                              onTapDown: _startHold,
                              onTapUp: (_) => _cancelHold(),
                              onTapCancel: _cancelHold,
                              child: Container(
                                width: 210,
                                height: 210,
                                decoration: BoxDecoration(
                                  color: kRingSurfaceColor,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: kRingBorderColor,
                                    width: 2,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x2E000000),
                                      blurRadius: 20,
                                      offset: Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.accessibility_new_rounded,
                                  size: 110,
                                  color: kRingIconColor,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 26),
                          const Text(
                            'Manten presionado 2 segundos',
                            style: TextStyle(
                              color: Color(0xFF204D7A),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            width: double.infinity,
                            constraints: const BoxConstraints(maxWidth: 520),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 20,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7FAFE),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0xFF4F8CC7),
                                width: 1.3,
                              ),
                            ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 360),
                              transitionBuilder: (child, animation) {
                                return SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0, 0.2),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  ),
                                );
                              },
                              child: Text(
                                responseText,
                                key: ValueKey(responseText),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF133F69),
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          // Text(
                          //   'Categoria: ${currentAnswer.category.label}',
                          //   style: const TextStyle(
                          //     color: Color(0xFF335E86),
                          //     fontSize: 14,
                          //     fontWeight: FontWeight.w600,
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isHolding)
            AnimatedBuilder(
              animation: _holdController,
              builder: (context, _) {
                return Positioned(
                  left: _pressPosition.dx - kRingLeftOffset,
                  top: _pressPosition.dy - kRingTopOffset,
                  child: IgnorePointer(
                    child: SizedBox(
                      width: kRingDiameter,
                      height: kRingDiameter,
                      child: CustomPaint(
                        painter: _HoldRingPainter(
                          progress: _holdController.value,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _HoldRingPainter extends CustomPainter {
  const _HoldRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.width / 2) - 3;

    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = kRingStrokeWidth
      ..color = kRingTrackColor
      ..strokeCap = StrokeCap.round;

    final fgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = kRingStrokeWidth
      ..color = kRingProgressColor
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _HoldRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
