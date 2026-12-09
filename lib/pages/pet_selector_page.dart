import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import 'home_page.dart';

class PetSelectorPage extends StatefulWidget {
  final int userId;
  final bool isChanging;

  const PetSelectorPage({
    super.key,
    required this.userId,
    this.isChanging = false,
  });

  @override
  State<PetSelectorPage> createState() => _PetSelectorPageState();
}

class _PetSelectorPageState extends State<PetSelectorPage> {
  int? selectedPetId;

  Future<void> selectPet() async {
    if (selectedPetId == null) return;

    await DBHelper.instance.selectPet(
      widget.userId,
      selectedPetId!,
    );

    if (!mounted) return;

    if (widget.isChanging) {
      Navigator.pop(context);
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => HomePage(userId: widget.userId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FFF8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              const SizedBox(height: 30),

// Title
              const Text(
                'Select Your Pet!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF318B16),
                ),
              ),

              const SizedBox(height: 4),

// Subtitle
              const Text(
                'Select your favorite pet to start manage',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF87A37E),
                ),
              ),

// Space above pet cards
              const Spacer(flex: 3),

// Pet cards
              Row(
                children: [
                  Expanded(
                    child: petCard(1, 'Momo'),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: petCard(2, 'Lala'),
                  ),
                ],
              ),

// Space below pet cards
              const Spacer(flex: 4),

// Confirm button
              SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton(
                  onPressed: selectedPetId == null ? null : selectPet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD3FFC5),
                    disabledBackgroundColor: const Color(0xFFD3FFC5),
                    foregroundColor: const Color(0xFF184A09),
                    disabledForegroundColor: const Color(0xFF184A09),
                    elevation: 0,
                    padding: EdgeInsets.zero,
                    side: const BorderSide(
                      color: Color(0xFF318B16),
                      width: 1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                  child: const Text(
                    'Select the pet',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget petCard(int petId, String petName) {
    final String imagePath =
        petId == 1 ? 'assets/images/momo.png' : 'assets/images/lala.png';

    final bool isSelected = selectedPetId == petId;

    final Color petColor =
        petId == 1 ? const Color(0xFF318B16) : const Color(0xFFD9B900);

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPetId = petId;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 182,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? const Color(0xFF318B16) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.16),
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Image.asset(
                imagePath,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              petName,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: petColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
