import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TextToSignScreen extends StatefulWidget {
  const TextToSignScreen({super.key});

  @override
  State<TextToSignScreen> createState() => _TextToSignScreenState();
}

class _TextToSignScreenState extends State<TextToSignScreen> {
  final TextEditingController _controller = TextEditingController();
  List<String> _signImages = [];
  bool _isConverting = false;

  // List of available GIFs from assets
  final List<String> _availableGifs = [
    "address", "ahemdabad", "all", "any questions", "are you angry", "are you hungry", 
    "assam", "august", "banana", "banaras", "banglore", "be careful", "bridge", 
    "cat", "christmas", "church", "cilinic", "dasara", "december", 
    "did you finish homework", "do you have money", "do you want something to drink", 
    "do you watch TV", "dont worry", "flower is beautiful", "good afternoon", 
    "good morning", "good question", "grapes", "hello", "hindu", "hyderabad", 
    "i am a clerk", "i am fine", "i am sorry", "i am thinking", "i am tired", 
    "i go to a theatre", "i had to say something but I forgot", "i like pink colour", 
    "i love to shop", "job", "july", "june", "karnataka", "kerala", "krishna", 
    "lets go for lunch", "mango", "may", "mile", "mumbai", "nagpur", 
    "nice to meet you", "open the door", "please call me later", "police station", 
    "post office", "pune", "punjab", "saturday", "shall I help you", 
    "shall we go together tommorow", "shop", "sign language interpreter", 
    "sit down", "stand up", "take care", "temple", "there was traffic jam", 
    "thursday", "toilet", "tomato", "tuesday", "usa", "village", "wednesday", 
    "what is the problem", "what is today's date", "what is your father do", 
    "what is your name", "whats up", "where is the bathroom", 
    "where is the police station", "you are wrong"
  ];

  void _convertTextToSigns() async {
    final text = _controller.text.toLowerCase().trim();
    if (text.isEmpty) return;

    setState(() {
      _isConverting = true;
      _signImages = [];
    });

    await Future.delayed(const Duration(milliseconds: 500));

    List<String> newImages = [];
    
    // Check if the entire phrase matches a GIF first
    if (_availableGifs.contains(text)) {
       newImages.add('assets/gifs/$text.gif');
    } else {
      // Split by space and check words
      // Note: This is a simple tokenizer. 
      // Ideally we would want to check phrases too, but for now we fallback to words -> chars
      // Since our GIF list has phrases like "are you hungry", exact match is better for those.
      
      // Let's optimize: try to match largest possible phrases? 
      // For this user request: simple check.
      
      // If we didn't find the WHOLE sentence, we break it down
      final words = text.split(' ');
      for (var word in words) {
        if (_availableGifs.contains(word)) {
          newImages.add('assets/gifs/$word.gif');
        } else {
          // Spell it out
          for (var char in word.runes) {
             var character = String.fromCharCode(char);
             if (RegExp(r'[a-z]').hasMatch(character)) {
                newImages.add('assets/letters/$character.jpg');
             }
          }
        }
        // Add space if not the last word
        // But we are adding images to a flat list. 
        // We can add a SPACER token
        if (word != words.last) {
           newImages.add('SPACE');
        }
      }
    }

    setState(() {
      _signImages = newImages;
      _isConverting = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          "Text to Sign",
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: TextField(
                controller: _controller,
                style: GoogleFonts.outfit(fontSize: 18),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: "Enter text to convert...",
                  hintStyle: GoogleFonts.outfit(color: Colors.grey[400]),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.send_rounded, color: Colors.deepPurple),
                    onPressed: _convertTextToSigns,
                  ),
                ),
                onSubmitted: (_) => _convertTextToSigns(),
              ),
            ),
            const SizedBox(height: 50),
            Expanded(
              child: _isConverting
                  ? const Center(child: CircularProgressIndicator(color: Colors.deepPurple))
                  : _signImages.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.translate_rounded, size: 128, color: Colors.grey[300]),
                              const SizedBox(height: 16),
                              Text(
                                "Type something to see signs!",
                                style: GoogleFonts.outfit(
                                  fontSize: 16,
                                  color: Colors.grey[400],
                                ),
                              ),
                            ],
                          ),
                        )
                      : GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 20,
                            mainAxisSpacing: 20,
                            childAspectRatio: 0.8,
                          ),
                          itemCount: _signImages.length,
                          itemBuilder: (context, index) {
                            final item = _signImages[index];
                            if (item == 'SPACE') {
                              return Container(
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(25),
                                ),
                                child: Text(
                                  "SPACE",
                                  style: GoogleFonts.outfit(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey[400],
                                  ),
                                ),
                              );
                            }
                            
                            final isGif = item.contains('.gif');
                            final name = item.split('/').last.split('.').first.toUpperCase();
                            final label = isGif ? "Word: $name" : "Sign: $name";

                            return Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(25),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 15,
                                    offset: const Offset(0, 8),
                                  )
                                ],
                              ),
                              child: Column(
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
                                      child: isGif 
                                       ? Image.asset(
                                            item,
                                            fit: BoxFit.contain, // GIFs might need contain
                                            width: double.infinity,
                                            errorBuilder: (context, error, stackTrace) => Container(
                                              color: Colors.grey[200],
                                              child: const Icon(Icons.broken_image),
                                            ),
                                          )
                                       : Image.asset(
                                            item,
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                            errorBuilder: (context, error, stackTrace) => Container(
                                              color: Colors.grey[200],
                                              child: const Icon(Icons.error_outline),
                                            ),
                                          ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                                    child: Text(
                                      label,
                                      style: GoogleFonts.outfit(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: isGif ? Colors.deepPurple : Colors.black87,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
