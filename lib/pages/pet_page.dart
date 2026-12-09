import 'dart:async';
import 'dart:math' as math;
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../database/db_helper.dart';
import '../models/pet_model.dart';
import '../theme.dart';
import '../utils/food_catalog.dart';
import 'pet_selector_page.dart';
import 'app_ui.dart';
import 'package:audioplayers/audioplayers.dart';

const String _kFont = 'Poppins';
const Color _kTextDark = Color(0xFF1F1F1F);

// ---------------------------------------------------------------------------
// Per-pet theme: Momo = green, Lala = yellow
// ---------------------------------------------------------------------------
class _PetTheme {
  final Color cardBg; // status card background
  final Color nameColor;
  final Color badgeBg; // "Lv." and "Exp +" badges
  final Color badgeText;
  final Color expText;
  final Color barTrack;
  final Color barFill;
  final Color foodBtnBg;
  final Color foodIcon;
  final Color sheetBg; // food menu background
  final Color sheetBorder; // food card border
  final Color sheetTitle;

  const _PetTheme({
    required this.cardBg,
    required this.nameColor,
    required this.badgeBg,
    required this.badgeText,
    required this.expText,
    required this.barTrack,
    required this.barFill,
    required this.foodBtnBg,
    required this.foodIcon,
    required this.sheetBg,
    required this.sheetBorder,
    required this.sheetTitle,
  });

  static const momo = _PetTheme(
    cardBg: Color(0xFFD3FFC5),
    nameColor: Color(0xFF318019),
    badgeBg: Color(0xFFA0FF83),
    badgeText: Color(0xFF349C15),
    expText: Color(0xFF329813),
    barTrack: Color(0xFFB8FFA2),
    barFill: Color(0xFF86E16A),
    foodBtnBg: Color(0xFFD3FFC5),
    foodIcon: Color(0xFF64C347),
    sheetBg: Color(0xFFEFFFEA),
    sheetBorder: Color(0xFF318B16),
    sheetTitle: Color(0xFF318B16),
  );

  static const lala = _PetTheme(
    cardBg: Color(0xFFFFFEDE),
    nameColor: Color(0xFFD4B60A),
    badgeBg: Color(0xFFFEEB83),
    badgeText: Color(0xFFD4B60A),
    expText: Color(0xFFD4B60A),
    barTrack: Color(0xFFFFFB8F),
    barFill: Color(0xFFF9E054),
    foodBtnBg: Color(0xFFFFFEDE),
    foodIcon: Color(0xFFFDDE33),
    sheetBg: Color(0xFFFFFDD2),
    sheetBorder: Color(0xFFF2D22E),
    sheetTitle: Color(0xFFE2C000),
  );
}

bool _isLala(PetModel pet) => pet.name.toLowerCase() == 'lala';

// Icon on the round button that opens the food menu.
const String _kFoodButtonIcon = 'assets/icons/food-outlined.svg';

// Set to false if your food SVGs are already colored and you want to keep
// their original colors.
const bool _tintFoodIcons = true;

// ---------------------------------------------------------------------------
// Hunger & mood shown under the status card
// ---------------------------------------------------------------------------
String _hungerLabel(PetModel pet) => pet.isHungry ? 'Hungry' : 'Full';

String _moodLabel(PetModel pet) {
  if (pet.isHungry) return 'Playful';
  final last = DateTime.tryParse(pet.lastFed);
  if (last != null && DateTime.now().difference(last).inHours < 3) {
    return 'Loved';
  }
  return 'Happy';
}

class PetPage extends StatefulWidget {
  final int userId;

  const PetPage({super.key, required this.userId});

  @override
  State<PetPage> createState() => _PetPageState();
}

class _PetPageState extends State<PetPage> with TickerProviderStateMixin {
  PetModel? _pet;
  List<FoodItem> _food = [];

  bool _loading = true;
  bool _bubbleVisible = false;
  bool _isBlinking = false;
  bool _bubbleCycleStarted = false;
  bool _menuOpen = false;

  String _bubble = '';
  String _rewardText = '';

  final math.Random _random = math.Random();

  late final AnimationController _idleController;
  late final AnimationController _tapController;

  // Created here (not in initState) so hot reload is safe.
  late final AnimationController _feedController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  final AudioPlayer _feedPlayer = AudioPlayer();
  Future<void> _playFeedSound() async {
    await _feedPlayer.stop();

    await _feedPlayer.play(
      AssetSource('sounds/num-num-num.mp3'),
    );
  }

  Timer? _blinkTimer;
  Timer? _bubbleTimer;
  Timer? _bubbleHideTimer;
  Timer? _blinkResetTimer;

  @override
  void initState() {
    super.initState();

    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);

    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _startBlinking();
    _load();
  }

  // ---- per-pet texts ------------------------------------------------------
  String _hungryText(PetModel pet) =>
      _isLala(pet) ? 'Im hungry!' : 'Feed me!';

  String _fedText(PetModel pet) => _isLala(pet) ? 'Yummy' : 'Yummy!';

  Future<void> _load() async {
    final db = DBHelper.instance;

    final pet = await db.getPet(widget.userId);
    final food = await db.getFoodItems(widget.userId);

    if (!mounted) return;

    setState(() {
      _pet = pet;
      _food = food;
      _loading = false;
    });

    // Preload images so there is no flicker when switching to the blink image.
    precacheImage(AssetImage(_emoji(pet)), context);
    precacheImage(AssetImage(_blinkImage(pet)), context);
    precacheImage(AssetImage(_levelIcon(pet)), context);

    // Start speech bubbles only once.
    if (!_bubbleCycleStarted) {
      _bubbleCycleStarted = true;

      if (pet.isHungry) {
        _showBubble(_hungryText(pet));
      }

      _bubbleTimer = Timer.periodic(
        const Duration(seconds: 10),
            (_) {
          final current = _pet;
          if (!mounted || current == null) return;

          if (current.isHungry) {
            _showBubble(_hungryText(current));
          } else {
            final messages = [
              'Hi!',
              'Have a nice day!',
              'Pet me, please!',
            ];

            final index = DateTime.now().second % messages.length;

            _showBubble(messages[index]);
          }
        },
      );
    }
  }

  void _showBubble(
      String message, {
        Duration duration = const Duration(seconds: 5),
      }) {
    _bubbleHideTimer?.cancel();

    if (!mounted) return;

    setState(() {
      _bubble = message;
      _bubbleVisible = true;
    });

    _bubbleHideTimer = Timer(duration, () {
      if (!mounted) return;

      setState(() {
        _bubbleVisible = false;
      });
    });
  }

  // Blink at random intervals (2.5 - 5.5 s), sometimes twice in a row.
  void _startBlinking() {
    _blinkTimer?.cancel();

    _blinkTimer = Timer(
      Duration(milliseconds: 2500 + _random.nextInt(3000)),
          () {
        if (!mounted) return;

        if (_pet != null) {
          _blinkOnce();

          if (_random.nextInt(4) == 0) {
            Future.delayed(const Duration(milliseconds: 260), () {
              if (mounted) _blinkOnce();
            });
          }
        }

        _startBlinking();
      },
    );
  }

  void _blinkOnce() {
    _blinkResetTimer?.cancel();

    setState(() {
      _isBlinking = true;
    });

    _blinkResetTimer = Timer(
      const Duration(milliseconds: 140),
          () {
        if (!mounted) return;

        setState(() {
          _isBlinking = false;
        });
      },
    );
  }

  void _onPetTap() {
    final messages = [
      'Wow!',
      'Yay!',
      'Hehe~',
      'Again!',
      'Oof',
      'Yippee!',
    ];

    final randomMessage = messages[Random().nextInt(messages.length)];

    _tapController.forward(from: 0);
    _showBubble(randomMessage);
  }

  void _openFoodMenu() {
    setState(() => _menuOpen = true);
  }

  void _closeFoodMenu() {
    setState(() => _menuOpen = false);
  }

  Future<void> _feed(FoodItem food) async {
    final pet = _pet;

    if (pet == null || food.quantity <= 0) return;

    final db = DBHelper.instance;

    await db.consumeFood(food.id!);

    int newExp = pet.exp + food.expValue;
    int newLevel = pet.level;

    while (newExp >= newLevel * 100) {
      newExp -= newLevel * 100;
      newLevel += 1;
    }

    final updated = pet.copyWith(
      exp: newExp,
      level: newLevel,
      lastFed: DateTime.now().toIso8601String(),
    );

    await db.updatePet(widget.userId, updated);

    if (!mounted) return;

    setState(() {
      _pet = updated;
      _rewardText = 'Exp +${food.expValue}';
    });
    _playFeedSound();
    _tapController.forward(from: 0);
    _feedController.forward(from: 0);
    _showBubble(_fedText(updated));

    final foodItems = await db.getFoodItems(widget.userId);

    if (!mounted) return;

    setState(() {
      _food = foodItems;
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _blinkResetTimer?.cancel();
    _bubbleTimer?.cancel();
    _bubbleHideTimer?.cancel();

    _idleController.dispose();
    _tapController.dispose();
    _feedController.dispose();
    _feedPlayer.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _pet == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final pet = _pet!;
    final theme = _isLala(pet) ? _PetTheme.lala : _PetTheme.momo;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background-pet-page.png'),
            fit: BoxFit.cover,
          ),
        ),
        // The food menu is drawn inside the body so the bottom nav stays
        // visible underneath it, like in the design.
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  _statusBar(pet, theme),
                  Expanded(
                    child: _petScene(pet, theme),
                  ),
                ],
              ),
            ),

            // Dim background while the food menu is open.
            Positioned.fill(
              child: IgnorePointer(
                ignoring: !_menuOpen,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _closeFoodMenu,
                  child: AnimatedOpacity(
                    opacity: _menuOpen ? 1 : 0,
                    duration: const Duration(milliseconds: 250),
                    child: const ColoredBox(color: Color(0x4D000000)),
                  ),
                ),
              ),
            ),

            // Food menu sheet.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: IgnorePointer(
                ignoring: !_menuOpen,
                child: AnimatedSlide(
                  offset: _menuOpen ? Offset.zero : const Offset(0, 1),
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  child: _FoodMenuSheet(
                    theme: theme,
                    petName: pet.name,
                    allFood: _food,
                    onClose: _closeFoodMenu,
                    onPick: (food) async {
                      _closeFoodMenu();
                      await _feed(food);
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: MainBottomNav(
        userId: widget.userId,
        currentIndex: 1,
        isRoot: true,
      ),
    );
  }

  String _emoji(PetModel pet) {
    return _isLala(pet)
        ? 'assets/images/lala-pet-page.png'
        : 'assets/images/momo-pet-page.png';
  }

  String _blinkImage(PetModel pet) {
    return _isLala(pet)
        ? 'assets/images/lala-blink.png'
        : 'assets/images/momo-blink.png';
  }

  // Icon shown in the status card. Change the folder/extension here if your
  // files are saved somewhere else.
  String _levelIcon(PetModel pet) {
    return _isLala(pet)
        ? 'assets/images/lala-level.png'
        : 'assets/images/momo-level.png';
  }

  // -------------------------------------------------------------------------
  // Status card (level icon, name, level, EXP bar)
  // -------------------------------------------------------------------------
  Widget _statusBar(PetModel pet, _PetTheme theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _statusCard(pet, theme),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _infoChip('Hunger', _hungerLabel(pet), theme),
              const SizedBox(width: 10),
              _infoChip('Mood', _moodLabel(pet), theme),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoChip(String label, String value, _PetTheme theme) {
    return Container(
      width: 130,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(235),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.sheetBorder.withAlpha(60)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: _kFont,
              fontSize: 9,
              color: AppColors.textGrey,
              height: 1.3,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: _kFont,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _kTextDark,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusCard(PetModel pet, _PetTheme theme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.cardBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PetSelectorPage(
                    userId: widget.userId,
                    isChanging: true,
                  ),
                ),
              ).then((_) => _load());
            },
            child: SizedBox(
              width: 50,
              height: 50,
              child: Image.asset(
                _levelIcon(pet),
                fit: BoxFit.contain,
                // Falls back to the normal pet image if the level icon
                // file is missing or has a different name/extension.
                errorBuilder: (_, __, ___) => Image.asset(
                  _emoji(pet),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        pet.name,
                        style: TextStyle(
                          fontFamily: _kFont,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: theme.nameColor,
                          height: 1.2,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: theme.badgeBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Lv. ${pet.level}',
                        style: TextStyle(
                          fontFamily: _kFont,
                          fontSize: 10,
                          color: theme.badgeText,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // EXP bar fills up smoothly instead of jumping.
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(
                      begin: 0,
                      end: pet.expProgress.toDouble().clamp(0.0, 1.0),
                    ),
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return LinearProgressIndicator(
                        value: value,
                        minHeight: 7,
                        backgroundColor: theme.barTrack,
                        color: theme.barFill,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${pet.exp}/${pet.expToNextLevel}',
            style: TextStyle(
              fontFamily: _kFont,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: theme.expText,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Pet scene
  // -------------------------------------------------------------------------
  Widget _petScene(PetModel pet, _PetTheme theme) {
    const double petWidth = 190.67;
    const double petHeight = 210.92;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pet: breathing + floating, squash & stretch jump, ground shadow, blink.
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
          AnimatedBuilder(
            animation: Listenable.merge([
              _idleController,
              _tapController,
            ]),
            builder: (context, child) {
              final idle = Curves.easeInOut.transform(
                _idleController.value,
              );

              final t = _tapController.value;

              // Fast up, slower down.
              final jump = math.sin(
                math.pi * Curves.easeOutCubic.transform(t),
              );

              // Positive squash = flatten, negative = stretch.
              double squash;
              if (t < 0.12) {
                squash = (t / 0.12) * 0.08;
              } else if (t < 0.7) {
                squash = -0.06 * jump;
              } else {
                final k = (t - 0.7) / 0.3;
                squash = 0.12 * math.sin(k * math.pi * 3) * (1 - k);
              }

              final wiggle = math.sin(t * math.pi * 4) * 0.05 * (1 - t);

              final breathY = 1 - 0.012 * idle;
              final breathX = 1 + 0.008 * idle;

              return SizedBox(
                width: petWidth,
                height: petHeight + 24,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  clipBehavior: Clip.none,
                  children: [
                    // Shadow shrinks while the pet jumps.
                    Positioned(
                      bottom: 0,
                      child: Transform.scale(
                        scale: 1 - 0.3 * jump - 0.04 * idle,
                        child: Opacity(
                          opacity: (0.2 * (1 - 0.5 * jump)).clamp(0.0, 1.0),
                          child: Container(
                            width: 120,
                            height: 16,
                            decoration: const BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.all(
                                Radius.elliptical(60, 8),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 10,
                      child: Transform.translate(
                        offset: Offset(0, -5 * idle - 34 * jump),
                        child: Transform.rotate(
                          angle: wiggle,
                          alignment: Alignment.bottomCenter,
                          child: Transform(
                            alignment: Alignment.bottomCenter,
                            transform: Matrix4.diagonal3Values(
                              (1 + squash * 0.8) * breathX,
                              (1 - squash) * breathY,
                              1,
                            ),
                            child: child,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
            child: GestureDetector(
              onTap: _onPetTap,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 60),
                child: Image.asset(
                  _isBlinking ? _blinkImage(pet) : _emoji(pet),
                  key: ValueKey(_isBlinking),
                  width: petWidth,
                  height: petHeight,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                ),
              ),
            ),
          ),
              const SizedBox(height: 2),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(220),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: theme.sheetBorder.withAlpha(70)),
                ),
                child: Text(
                  'Tap your pet for some love',
                  style: TextStyle(
                    fontFamily: _kFont,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: theme.nameColor,
                  ),
                ),
              ),
            ],
          ),

          // Speech bubble (in front of the pet): pop + fade + small slide
          Positioned(
            top: 120,
            right: 0,
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: _bubbleVisible && _bubble.isNotEmpty ? 1 : 0,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                child: AnimatedSlide(
                  offset: _bubbleVisible
                      ? Offset.zero
                      : const Offset(0, 0.12),
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  child: AnimatedScale(
                    scale: _bubbleVisible ? 1 : 0.6,
                    alignment: Alignment.bottomLeft,
                    duration: const Duration(milliseconds: 400),
                    curve:
                    _bubbleVisible ? Curves.easeOutBack : Curves.easeIn,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 5,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          // Text is balanced so the lines are even and the
                          // bubble hugs the text with equal padding.
                          child: _BubbleText(
                            text: _bubble,
                            maxWidth: 130,
                            style: const TextStyle(
                              fontFamily: _kFont,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: _kTextDark,
                              height: 1.35,
                            ),
                          ),
                        ),
                        // Tail pointing down-left toward the pet
                        Transform.translate(
                          offset: const Offset(22, -8),
                          child: Transform.rotate(
                            angle: math.pi / 4,
                            child: Container(
                              width: 14,
                              height: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Heart particles + EXP badge when feeding.
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _feedController,
              builder: (context, _) {
                final t = _feedController.value;

                if (t == 0 || t == 1) return const SizedBox.shrink();

                final eased = Curves.easeOutCubic.transform(t);
                final fade =
                (1 - Curves.easeIn.transform(t)).clamp(0.0, 1.0);

                const symbols = ['❤️', '✨', '💚', '✨', '❤️'];

                return Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    for (int i = 0; i < symbols.length; i++)
                      Transform.translate(
                        offset: Offset(
                          (i - 2) * 38.0 * eased,
                          -60 - (70 + (i % 2) * 30) * eased,
                        ),
                        child: Opacity(
                          opacity: fade,
                          child: Transform.scale(
                            scale: 0.6 + 0.6 * math.sin(t * math.pi),
                            child: Text(
                              symbols[i],
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),
                        ),
                      ),
                    // Small "Exp +N" pill at the upper left of the pet.
                    Transform.translate(
                      offset: Offset(-60, -125 - 40 * eased),
                      child: Opacity(
                        opacity: fade,
                        child: Transform.scale(
                          scale: 0.7 +
                              0.3 *
                                  Curves.easeOutBack.transform(
                                    (t * 5).clamp(0.0, 1.0),
                                  ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: theme.badgeBg,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              _rewardText,
                              style: TextStyle(
                                fontFamily: _kFont,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: theme.badgeText,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // Food button
          Positioned(
            bottom: 20,
            child: GestureDetector(
              onTap: _openFoodMenu,
              child: Container(
                width: 80,
                height: 80,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: theme.foodBtnBg,
                  shape: BoxShape.circle,
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: SvgPicture.asset(
                  _kFoodButtonIcon,
                  width: 34,
                  height: 34,
                  fit: BoxFit.contain,
                  // Remove this line if your SVG is already colored.
                  colorFilter: ColorFilter.mode(
                    theme.foodIcon,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Speech bubble text with balanced line wrapping.
// Finds the narrowest width that keeps the same number of lines, so text like
// "im hungry i need fud plz" wraps evenly instead of leaving one lonely word.
// ---------------------------------------------------------------------------
class _BubbleText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final double maxWidth;

  const _BubbleText({
    required this.text,
    required this.style,
    required this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      textScaler: MediaQuery.textScalerOf(context),
    );

    painter.layout(maxWidth: maxWidth);
    final lines = painter.computeLineMetrics().length;

    double lo = 0;
    double hi = maxWidth;
    for (int i = 0; i < 14; i++) {
      final mid = (lo + hi) / 2;
      painter.layout(maxWidth: mid);
      if (painter.computeLineMetrics().length <= lines) {
        hi = mid;
      } else {
        lo = mid;
      }
    }

    // Small buffer so floating point rounding never adds an extra line.
    final width = math.min(maxWidth, hi.ceilToDouble() + 2);
    painter.dispose();

    return SizedBox(
      width: width,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: style,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Food menu (bottom sheet drawn inside the page body)
// ---------------------------------------------------------------------------
class _FoodEntry {
  final String label;
  final String? iconAsset;
  final String emoji;
  final int quantity;
  final FoodItem? item;

  const _FoodEntry({
    required this.label,
    required this.iconAsset,
    required this.emoji,
    required this.quantity,
    required this.item,
  });
}

class _FoodMenuSheet extends StatelessWidget {
  final _PetTheme theme;
  final String petName;
  final List<FoodItem> allFood;
  final ValueChanged<FoodItem> onPick;
  final VoidCallback onClose;

  const _FoodMenuSheet({
    required this.theme,
    required this.petName,
    required this.allFood,
    required this.onPick,
    required this.onClose,
  });

  // Every catalog food is always listed (0 available = dimmed), then any
  // extra food from the DB that is not in the catalog.
  List<_FoodEntry> _entries() {
    final entries = <_FoodEntry>[];
    final used = <FoodItem>{};

    for (final spec in kFoodCatalog) {
      FoodItem? match;
      for (final f in allFood) {
        if (!used.contains(f) && foodSpecFor(f.name) == spec) {
          match = f;
          break;
        }
      }
      if (match != null) used.add(match);

      entries.add(_FoodEntry(
        label: spec.label,
        iconAsset: spec.asset,
        emoji: '',
        quantity: match?.quantity ?? 0,
        item: match,
      ));
    }

    for (final f in allFood) {
      if (used.contains(f)) continue;
      entries.add(_FoodEntry(
        label: f.name,
        iconAsset: foodSpecFor(f.name)?.asset,
        emoji: f.emoji,
        quantity: f.quantity,
        item: f,
      ));
    }

    return entries;
  }

  Widget _foodCard(_FoodEntry e) {
    final locked = e.item == null || e.quantity <= 0;

    return GestureDetector(
      onTap: locked ? null : () => onPick(e.item!),
      child: Opacity(
        opacity: locked ? 0.4 : 1,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.sheetBorder.withAlpha(90),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (e.iconAsset != null)
                SvgPicture.asset(
                  e.iconAsset!,
                  width: 32,
                  height: 32,
                  fit: BoxFit.contain,
                  colorFilter: _tintFoodIcons
                      ? ColorFilter.mode(theme.sheetBorder, BlendMode.srcIn)
                      : null,
                )
              else
                Text(e.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(height: 6),
              Text(
                e.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: _kFont,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _kTextDark,
                  height: 1.2,
                ),
              ),
              Text(
                '${e.quantity} available',
                style: TextStyle(
                  fontFamily: _kFont,
                  fontSize: 9,
                  color: theme.sheetTitle,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries();
    final xp = allFood.isNotEmpty ? allFood.first.expValue : 10;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      decoration: BoxDecoration(
        color: theme.sheetBg,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(28),
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: theme.sheetBorder.withAlpha(70),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Choose a snack',
                      style: TextStyle(
                        fontFamily: _kFont,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: theme.sheetTitle,
                      ),
                    ),
                    Text(
                      'A tasty treat earns your pet +$xp XP',
                      style: TextStyle(
                        fontFamily: _kFont,
                        fontSize: 10,
                        color: theme.sheetTitle,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onClose,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: theme.sheetTitle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.4,
            ),
            child: GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.05,
              padding: EdgeInsets.zero,
              children: entries.map(_foodCard).toList(),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Tap a snack to feed $petName',
            style: TextStyle(
              fontFamily: _kFont,
              fontSize: 10,
              color: theme.sheetTitle,
            ),
          ),
        ],
      ),
    );
  }
}