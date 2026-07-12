import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lottie/lottie.dart';
import 'package:skillhub/pages/home_pageforStudent.dart';

class CreateStudentID extends StatefulWidget {
  @override
  _CreateStudentIDState createState() => _CreateStudentIDState();
}

class _CreateStudentIDState extends State<CreateStudentID> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController studentIdController = TextEditingController();
  String? selectedBranch;
  String? selectedYear;
  String? selectedCollege;
  File? _imageFile;
  String? _imageUrl;
  bool _isLoading = false;

  final List<String> branches = ["CO", "IT", "AIDS"];
  final List<String> years = ["FE", "SE", "TE", "BE"];
  final List<String> colleges = ["Datta Meghe College of Engineering, Airoli", "AC Patil College of Engineering", "Terna College of Engineering", "D Y Patil College of Engineering", "Lokmanya Tilak College of Engineering"];

  @override
  void initState() {
    super.initState();
    _checkIfUserExists();
  }

  Future<void> _checkIfUserExists() async {
    final User? user = _auth.currentUser;
    if (user == null) return;

    String userEmail = user.email ?? "";

    // Query to check if email exists in the database
    DatabaseEvent event = await _database.child("students").once();
    DataSnapshot snapshot = event.snapshot;

    if (snapshot.value != null) {
      Map<dynamic, dynamic> students = snapshot.value as Map<dynamic, dynamic>;

      for (var key in students.keys) {
        var student = students[key];
        if (student["email"] == userEmail) {
          // Match found! Navigate to HomeScreenForStudent
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => HomeScreenForStdudent()),
          );
          return; // Exit function
        }
      }
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker _picker = ImagePicker();
    final XFile? pickedFile =
    await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<String?> _uploadImage() async {
    if (_imageFile == null) return null;
    try {
      String uid = _auth.currentUser!.uid;
      Reference storageRef =
      FirebaseStorage.instance.ref().child('profile_pictures/$uid.jpg');
      await storageRef.putFile(_imageFile!);
      return await storageRef.getDownloadURL();
    } catch (e) {
      print("Image Upload Error: $e");
      return null;
    }
  }

  Future<void> _createAccount() async {
    if (nameController.text.isEmpty ||
        studentIdController.text.isEmpty ||
        selectedBranch == null ||
        selectedYear == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Please fill all fields!")));
      return;
    }

    setState(() {
      _isLoading = true;
    });

    String? imageUrl = await _uploadImage();
    String studentId = studentIdController.text;
    String uid = _auth.currentUser!.uid;

    await _database.child("students").child(studentId).set({
      "name": nameController.text,
      "studentID": studentId,
      "branch": selectedBranch,
      "College": selectedCollege,
      "year": selectedYear,
      "profilePic": imageUrl ?? "",
      "email": _auth.currentUser!.email,
      "uid": uid,
    });

    setState(() {
      _isLoading = false;
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => HomeScreenForStdudent()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final User? user = _auth.currentUser;
    return Scaffold(
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Color(0xffF2F0EF), //off white
              Color(0xffF2F0EF), //off white
            ],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 50),
                Text(
                  "Create Account",
                  style: GoogleFonts.blinker(
                    color: Colors.black, // Set color to white to ensure the gradient is visible
                    fontSize: 44,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 60),
                GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.white,
                    backgroundImage: _imageFile != null
                        ? FileImage(_imageFile!)
                        : AssetImage("lib/assets/images/finaluser.jpg") as ImageProvider,
                    child: _imageFile == null
                        ? Icon(Icons.camera_alt, size: 30, color: Colors.transparent)
                        : null,
                  ),
                ),

                SizedBox(height: 40),
                _buildTextField(nameController, "Full Name"),
                SizedBox(height: 10),
                _buildTextField(studentIdController, "Student ID"),
                SizedBox(height: 10),
                _buildDropdown("Branch", branches, selectedBranch,
                        (value) => setState(() => selectedBranch = value)),
                SizedBox(height: 10),
                _buildDropdown("Year", years, selectedYear,
                        (value) => setState(() => selectedYear = value)),
                SizedBox(height: 10),
                _buildDropdown("Select College", colleges, selectedCollege,
                        (value) => setState(() => selectedCollege = value)),
                SizedBox(height: 60),
                _isLoading
                ? Center(
              child: Lottie.asset(
                'lib/assets/lottieAnimations/newTimer.json', // Make sure to add a Lottie JSON file in the assets folder
                width: 200,
                height: 200,
                fit: BoxFit.cover,
              ),
            )
                : Center(
              child: ElevatedButton(
                onPressed: _createAccount,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black, // Background color
                  foregroundColor: Colors.white, // Text color
                  padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                  minimumSize: Size(200, 0), // Explicitly setting width
                ),
                child: Text(
                  "Get Started",
                  style: GoogleFonts.blinker(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      cursorColor: Colors.black, // Ensures the cursor color is orange
      style: GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54), // Text color remains orange
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
        hintStyle:  GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.black,),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.black,), // Always orange
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.black, width: 2), // Thicker when focused
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.black,), // Always orange
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.black, width: 2), // Thicker when focused
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items, String? value,
      ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      style:  GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
      value: value,
      decoration: InputDecoration(
        labelText: label,
        hintStyle:  GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
        labelStyle: GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color:  Colors.black,),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color:  Colors.black,), // Always orange
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color:  Colors.black, width: 2), // Thicker when focused
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color:  Colors.black,), // Always orange
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color:  Colors.black, width: 2), // Thicker when focused
        ),
      ),
      dropdownColor: Colors.white, // Keep dropdown background white
      iconEnabledColor:  Colors.black54, // Dropdown arrow color
      items: items
          .map((item) => DropdownMenuItem(value: item, child: Text(item,style: TextStyle(
        color:  Colors.black54,
      ),)))
          .toList(),
      onChanged: onChanged,
    );

  }
}