import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:skillhub/designOne/designOne.dart';
import 'package:url_launcher/url_launcher.dart';

import 'googleAi.dart';
import 'loadingAnimation.dart';
import 'mcqtest.dart';



final List<Color> predefinedColors = [
  Colors.teal,
  Colors.teal,

];



class UserInfoPage extends StatefulWidget {
  const UserInfoPage({super.key,});


  @override
  State<UserInfoPage> createState() => _UserInfoPageState();
}

class _UserInfoPageState extends State<UserInfoPage> {
  final _formKey = GlobalKey<FormState>();
  File? _imageFile;
  File? _achievementImageFile;
  File? _projectImageFile;
  File? _resumeFile;




  TextEditingController nameController = TextEditingController();
  TextEditingController aboutyourselfController = TextEditingController();
  TextEditingController useremailController = TextEditingController();
  TextEditingController usertitleController = TextEditingController();
  TextEditingController skillsController = TextEditingController();
  TextEditingController achievementsController = TextEditingController();
  //TextEditingController linkedinController = TextEditingController();
  //TextEditingController githubController = TextEditingController();
  //TextEditingController portfolioController = TextEditingController();
  TextEditingController toolsController = TextEditingController();
  TextEditingController achievementTitleController = TextEditingController();
  TextEditingController achievementDescriptionController = TextEditingController();
  TextEditingController softSkillsController = TextEditingController();
  //TextEditingController instagramController = TextEditingController();
  //TextEditingController whatsappController = TextEditingController();
  //TextEditingController facebookController = TextEditingController();

  TextEditingController projectTitleController = TextEditingController();
  TextEditingController projectDescriptionController = TextEditingController();
  TextEditingController techStackController = TextEditingController();
  TextEditingController githubLinkController = TextEditingController();
  TextEditingController youtubeLinkController = TextEditingController();


  TextEditingController experienceTitleController = TextEditingController();
  TextEditingController experienceDescriptionController = TextEditingController();


  TextEditingController monthofexperienceContoller = TextEditingController();
  TextEditingController InternshipCompletedContoller = TextEditingController();
  TextEditingController ProjectCompletedContoller = TextEditingController();
  TextEditingController NoofSkillsController = TextEditingController();



  List<String> skillsList = [];
  List<Color> skillColors = [];
  List<Map<String, dynamic>> achievementsList = [];
  List<Map<String, dynamic>> projectsList = [];
  List<Map<String, dynamic>> experienceList = [];

  List<String> softSkillsList = [];
  List<Color> softSkillsColors = [];
  int softSkillColorIndex = 0;

  bool isLoading = false;


  List<String> toolsList = [];
  List<Color> languageColors = [];
  int languageColorIndex = 0; // To keep track of which color to use for languages



  Future<void> _pickAchievementImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _achievementImageFile = File(pickedFile.path);
      });
    }
  }


  Future<void> _pickProjectImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _projectImageFile = File(pickedFile.path);
      });
    }
  }


  void _addSoftSkill() {
    if (softSkillsController.text.isNotEmpty) {
      setState(() {
        // Add the soft skill to the list
        softSkillsList.add(softSkillsController.text);

        // Add the color from the predefinedColors list in sequence
        softSkillsColors.add(predefinedColors[softSkillColorIndex]);

        // Move to the next color, reset to 0 if the end of the list is reached
        softSkillColorIndex = (softSkillColorIndex + 1) % predefinedColors.length;

        // Clear the soft skill input field
        softSkillsController.clear();
      });
    }
  }


  void _addAchievement() {
    if (achievementTitleController.text.isNotEmpty) {
      setState(() {
        achievementsList.add({
          "title": achievementTitleController.text,
          "image": _achievementImageFile,
          "description": achievementDescriptionController.text,
        });

        // Clear the input fields after adding the achievement
        achievementTitleController.clear();
        achievementDescriptionController.clear();
        _achievementImageFile = null;
      });
    }
  }


  void _addProjects() {
    if (projectTitleController.text.isNotEmpty) {
      setState(() {
        projectsList.add({
          "title": projectTitleController.text,
          // Store the file if provided; if not, leave it as null
          "image": _projectImageFile,
          "description": projectDescriptionController.text,
          "techstack": techStackController.text,
          "projectgithublink": githubLinkController.text,
          "projectyoutubelink": youtubeLinkController.text,
        });

        // Clear the input fields after adding the project
        projectTitleController.clear();
        projectDescriptionController.clear();
        techStackController.clear();
        githubLinkController.clear();
        youtubeLinkController.clear();
        _projectImageFile = null;
      });
    }
  }

  void _addExperiences() {
    if (experienceTitleController.text.isNotEmpty) {
      setState(() {
        experienceList.add({
          "title": experienceTitleController.text,
          "description": experienceDescriptionController.text,
        });

        // Clear the input fields after adding the project
        experienceTitleController.clear();
        experienceDescriptionController.clear();
      });
    }
  }




  void _addTools() {
    if (toolsController.text.isNotEmpty) {
      setState(() {
        // Add the language text to the list
        toolsList.add(toolsController.text);

        // Add the color from the predefinedColors list in sequence
        languageColors.add(predefinedColors[languageColorIndex]);

        // Move to the next color, reset to 0 if the end of the list is reached
        languageColorIndex = (languageColorIndex + 1) % predefinedColors.length;

        // Clear the language input field
        toolsController.clear();
      });
    }
  }


  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  void _pickResumeFile() async {
    // Allow only PDF files
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _resumeFile = File(result.files.single.path!);
      });
    } else {
      // User canceled the picker or no file was selected
      print("No file selected");
    }
  }




  int colorIndex = 0; // Declare a variable to track the color index

  void _addSkill() {
    if (skillsController.text.isNotEmpty) {
      setState(() {
        // Add the skill text to the list
        skillsList.add(skillsController.text);

        // Add the color from the predefinedColors list in sequence
        skillColors.add(predefinedColors[colorIndex]);

        // Move to the next color, reset to 0 if the end of the list is reached
        colorIndex = (colorIndex + 1) % predefinedColors.length;

        // Clear the skill input field
        skillsController.clear();
      });
    }
  }

  void _saveUserInfo() {
    if (_formKey.currentState!.validate()) {
      print("User Info Saved!");
      // Here you can add logic to save user info to a database or backend
    }
  }

  // void saveUserData() async {
  //   setState(() {
  //     isLoading = true;
  //   });
  //
  //   try {
  //     User? user = FirebaseAuth.instance.currentUser;
  //     if (user == null) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text("User not logged in!")),
  //       );
  //       setState(() {
  //         isLoading = false;
  //       });
  //       return;
  //     }
  //
  //     // Validate required fields
  //     List<String> missingFields = [];
  //     if (nameController.text.trim().isEmpty) missingFields.add("Name");
  //     if (aboutyourselfController.text.trim().isEmpty) missingFields.add("Degree");
  //     if (useremailController.text.trim().isEmpty) missingFields.add("University");
  //     if (usertitleController.text.trim().isEmpty) missingFields.add("User Title");
  //     if (_imageFile == null) missingFields.add("Profile Picture");
  //     if (_resumeFile == null) missingFields.add("Resume File");
  //     if (skillsList.isEmpty) missingFields.add("Skills");
  //     if (softSkillsList.isEmpty) missingFields.add("Soft Skills");
  //     if (toolsList.isEmpty) missingFields.add("Languages");
  //     if (achievementsList.isEmpty) missingFields.add("Achievements");
  //     if (experienceList.isEmpty) missingFields.add("Experiences");
  //     if (projectsList.isEmpty) missingFields.add("Projects");
  //     if (user.email!.trim().isEmpty) missingFields.add("Email");
  //
  //     if (missingFields.isNotEmpty) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text("Missing required fields: ${missingFields.join(", ")}")),
  //       );
  //       setState(() {
  //         isLoading = false;
  //       });
  //       return;
  //     }
  //
  //     String email = user.email!;
  //     String profilePictureUrl = "";
  //     String resumeFileUrl = "";
  //
  //     DatabaseReference counterRef = FirebaseDatabase.instance.ref("userCounter");
  //     DataSnapshot snapshot = await counterRef.get();
  //     int currentCounter = snapshot.exists ? snapshot.value as int : 0;
  //     String userId = "User${(currentCounter + 1).toString().padLeft(6, '0')}";
  //
  //     // Upload profile picture if available
  //     if (_imageFile != null) {
  //       //profilePictureUrl = await _uploadImageToFirebase(_imageFile!, "profile_pictures/${user.uid}");
  //       profilePictureUrl = await _uploadImageToFirebase(_imageFile!, "profile_pictures/${user.uid}/$userId");
  //     }
  //
  //     // Upload resume file if available; ensure it's a PDF
  //     if (_resumeFile != null) {
  //       resumeFileUrl = await _uploadImageToFirebase(_resumeFile!, "resumes/${user.uid}");
  //       // Alternatively, if you have a separate function for file uploads:
  //       // resumeFileUrl = await _uploadFileToFirebase(_resumeFile!, "resumes/${user.uid}");
  //     }
  //
  //     List<Map<String, dynamic>> uploadedAchievements = [];
  //     for (var achievement in achievementsList) {
  //       String imageUrl = "";
  //       if (achievement["image"] != null) {
  //         imageUrl = await _uploadImageToFirebase(
  //           achievement["image"],
  //           "achievements/${user.uid}/${achievement["title"]}",
  //         );
  //       }else {
  //         imageUrl = "https://www.infopedia.ai/no-image.png";
  //       }
  //       uploadedAchievements.add({
  //         "title": achievement["title"],
  //         "description": achievement["description"],
  //         "image": imageUrl,
  //       });
  //     }
  //
  //     List<Map<String, dynamic>> uploadedProjects = [];
  //     for (var projects in projectsList) {
  //       String projectImageUrl = "";
  //       // If a file is provided, upload it; otherwise, use the default image asset path.
  //       if (projects["image"] != null) {
  //         projectImageUrl = await _uploadImageToFirebase(
  //           projects["image"],
  //           "achievements/${user.uid}/${projects["title"]}",
  //         );
  //       } else {
  //         projectImageUrl = "https://www.infopedia.ai/no-image.png";
  //       }
  //       uploadedProjects.add({
  //         "title": projects["title"],
  //         "description": projects["description"],
  //         "techstack": projects["techstack"],
  //         "projectgithublink": projects["projectgithublink"],
  //         "projectyoutubelink": projects["projectyoutubelink"],
  //         "image": projectImageUrl,
  //       });
  //     }
  //
  //     List<Map<String, dynamic>> uploadexperiences = [];
  //     for (var experiences in experienceList) {
  //       uploadexperiences.add({
  //         "title": experiences["title"],
  //         "description": experiences["description"],
  //       });
  //     }
  //
  //
  //     DatabaseReference userRef = FirebaseDatabase.instance.ref("Users/$userId");
  //
  //     Map<String, dynamic> userData = {
  //       "personalInfo": {
  //         "fullName": nameController.text.trim(),
  //         "aboutyourself": aboutyourselfController.text.trim(),
  //         "useremail": useremailController.text.trim(),
  //         "usertitle": usertitleController.text.trim(),
  //         "profilePicture": profilePictureUrl,
  //       },
  //       "NoofSKills": NoofSkillsController.text.trim(),
  //       "MonthsofExperience": monthofexperienceContoller.text.trim(),
  //       "InternshipsCompleted": InternshipCompletedContoller.text.trim(),
  //       "NoofProjectsCompleted": ProjectCompletedContoller.text.trim(),
  //       "skills": skillsList,
  //       "softSkills": softSkillsList,
  //       "tools": toolsList,
  //       "resumefile": resumeFileUrl,
  //       "achievements": uploadedAchievements,
  //       "experiences": uploadexperiences,
  //       "projects": uploadedProjects,
  //       "accountLinks": {
  //         "email": email.trim(),
  //       },
  //     };
  //
  //     await userRef.set(userData);
  //     await counterRef.set(currentCounter + 1);
  //
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("User data saved successfully!")),
  //     );
  //
  //     if (skillsList.isNotEmpty) {
  //       Navigator.push(
  //         context,
  //         MaterialPageRoute(
  //           builder: (context) => MCQGeneratorScreen(
  //             skillsList: skillsList,
  //             onTestComplete: saveUserData,
  //           ),
  //         ),
  //       );
  //     } else {
  //       print("Error: Skills list is empty!");
  //     }
  //
  //
  //
  //
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("Error: ${e.toString()}")),
  //     );
  //   } finally {
  //     setState(() {
  //       isLoading = false;
  //     });
  //   }
  // }



  void saveUserData() async {
    if (skillsList.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => MCQGeneratorScreen(
            skillsList: skillsList,
            onTestComplete: storeUserData, // Calls storeUserData after MCQ completion
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: Skills list is empty!")),
      );
    }
  }

  void storeUserData() async {
    setState(() {
      isLoading = true;
    });

    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("User not logged in!")),
        );
        setState(() {
          isLoading = false;
        });
        return;
      }

      // Validate required fields
      List<String> missingFields = [];
      if (nameController.text.trim().isEmpty) missingFields.add("Name");
      if (aboutyourselfController.text.trim().isEmpty) missingFields.add("Degree");
      if (useremailController.text.trim().isEmpty) missingFields.add("University");
      if (usertitleController.text.trim().isEmpty) missingFields.add("User Title");
      if (_imageFile == null) missingFields.add("Profile Picture");
      if (_resumeFile == null) missingFields.add("Resume File");
      if (softSkillsList.isEmpty) missingFields.add("Soft Skills");
      if (toolsList.isEmpty) missingFields.add("Languages");
      if (achievementsList.isEmpty) missingFields.add("Achievements");
      if (experienceList.isEmpty) missingFields.add("Experiences");
      if (projectsList.isEmpty) missingFields.add("Projects");
      if (user.email!.trim().isEmpty) missingFields.add("Email");

      if (missingFields.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Missing required fields: ${missingFields.join(", ")}")),
        );
        setState(() {
          isLoading = false;
        });
        return;
      }

      String email = user.email!;
      String profilePictureUrl = "";
      String resumeFileUrl = "";

      DatabaseReference counterRef = FirebaseDatabase.instance.ref("userCounter");
      DataSnapshot snapshot = await counterRef.get();
      int currentCounter = snapshot.exists ? snapshot.value as int : 0;
      String userId = "User${(currentCounter + 1).toString().padLeft(6, '0')}";

      if (_imageFile != null) {
        profilePictureUrl = await _uploadImageToFirebase(_imageFile!, "profile_pictures/${user.uid}/$userId");
      }

      if (_resumeFile != null) {
        resumeFileUrl = await _uploadImageToFirebase(_resumeFile!, "resumes/${user.uid}");
      }

      List<Map<String, dynamic>> uploadedAchievements = [];
      for (var achievement in achievementsList) {
        String imageUrl = achievement["image"] != null
            ? await _uploadImageToFirebase(achievement["image"], "achievements/${user.uid}/${achievement["title"]}")
            : "https://www.infopedia.ai/no-image.png";

        uploadedAchievements.add({
          "title": achievement["title"],
          "description": achievement["description"],
          "image": imageUrl,
        });
      }

      List<Map<String, dynamic>> uploadedProjects = [];
      for (var project in projectsList) {
        String projectImageUrl = project["image"] != null
            ? await _uploadImageToFirebase(project["image"], "projects/${user.uid}/${project["title"]}")
            : "https://www.infopedia.ai/no-image.png";

        uploadedProjects.add({
          "title": project["title"],
          "description": project["description"],
          "techstack": project["techstack"],
          "projectgithublink": project["projectgithublink"],
          "projectyoutubelink": project["projectyoutubelink"],
          "image": projectImageUrl,
        });
      }

      List<Map<String, dynamic>> uploadedExperiences = [];
      for (var experience in experienceList) {
        uploadedExperiences.add({
          "title": experience["title"],
          "description": experience["description"],
        });
      }

      DatabaseReference userRef = FirebaseDatabase.instance.ref("Users/$userId");

      Map<String, dynamic> userData = {
        "personalInfo": {
          "fullName": nameController.text.trim(),
          "aboutyourself": aboutyourselfController.text.trim(),
          "useremail": useremailController.text.trim(),
          "usertitle": usertitleController.text.trim(),
          "profilePicture": profilePictureUrl,
        },
        "NoofSKills": NoofSkillsController.text.trim(),
        "MonthsofExperience": monthofexperienceContoller.text.trim(),
        "InternshipsCompleted": InternshipCompletedContoller.text.trim(),
        "NoofProjectsCompleted": ProjectCompletedContoller.text.trim(),
        "skills": skillsList,
        "softSkills": softSkillsList,
        "tools": toolsList,
        "resumefile": resumeFileUrl,
        "achievements": uploadedAchievements,
        "experiences": uploadedExperiences,
        "projects": uploadedProjects,
        "accountLinks": {
          "email": email.trim(),
        },
      };

      await userRef.set(userData);
      await counterRef.set(currentCounter + 1);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("User data saved successfully!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}")),
      );
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }



// Function to upload image to Firebase Storage and return download URL
  Future<String> _uploadImageToFirebase(File imageFile, String path) async {
    Reference storageRef = FirebaseStorage.instance.ref().child(path);
    UploadTask uploadTask = storageRef.putFile(imageFile);
    TaskSnapshot snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF2F0EF), //off white,
      appBar: AppBar(
        title: Text(
          "Create Profile",
          style: GoogleFonts.blinker(fontSize: 34, fontWeight: FontWeight.w600, color: Colors.black),
        ),
        centerTitle: true,
        backgroundColor: Color(0xffF2F0EF), //off white
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.black,
                  backgroundImage: _imageFile != null ? FileImage(_imageFile!) : null,
                  child: _imageFile == null
                      ? Icon(Icons.person, size: 50, color: Colors.white)
                      : null,
                ),
              ),
              SizedBox(
                height: 20,
              ),
              _buildTextField(nameController, "Name", Icons.person),
              _buildTextField(usertitleController, "Title (Ex: Web Developer)", Icons.date_range,),
              _buildTextField(aboutyourselfController, "About Yourself", Icons.book),
              _buildTextField(useremailController, "Email", Icons.account_balance),
              SizedBox(
                height: 10,
              ),
              TextFormField(

                style: GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
                controller: InternshipCompletedContoller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined, color: Colors.black, ),
                  //hintText: 'No of Internship Completed',
                  labelText: 'No of Internship Completed',
                  labelStyle: GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
                  hintStyle: GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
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
              ),
              SizedBox(
                height: 10,
              ),



              SizedBox(
                height: 20,
              ),
              Text("Skills", style: GoogleFonts.blinker(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),),

              SizedBox(
                height: 10,
              ),
              TextFormField(
                style: GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
                controller: NoofSkillsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined, color: Colors.black),
                  // hintText: 'No of Skills',
                  labelText: 'No of Skills',
                  labelStyle: GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
                  hintStyle: GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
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
              ),
              SizedBox(
                height: 10,
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(skillsController, "Skills", Icons.star),
                  ),
                  IconButton(
                    icon: Icon(Icons.add_circle, color: Colors.black, size: 35),
                    onPressed: _addSkill,
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: List.generate(skillsList.length, (index) {
                  return Chip(
                    label: Text(skillsList[index], style: GoogleFonts.blinker(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),),
                    backgroundColor: Colors.black,
                    deleteIcon: Icon(Icons.close, color: Colors.white),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100), // Apply the border radius here
                    ),
                    onDeleted: () {
                      setState(() {
                        skillsList.removeAt(index);
                        skillColors.removeAt(index);
                      });
                    },
                  );
                }),
              ),

              Row(
                children: [
                  Expanded(
                    child: _buildTextField(softSkillsController, "Soft Skills", Icons.accessibility),
                  ),
                  IconButton(
                    icon: Icon(Icons.add_circle, color: Colors.black, size: 35),
                    onPressed: _addSoftSkill,
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: List.generate(softSkillsList.length, (index) {
                  return Chip(
                    label: Text(softSkillsList[index], style: GoogleFonts.blinker(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),),
                    // backgroundColor: softSkillsColors[index],  if you want multiple colors
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100), // Apply the border radius here
                    ),
                    deleteIcon: Icon(Icons.close, color: Colors.white),
                    onDeleted: () {
                      setState(() {
                        softSkillsList.removeAt(index);
                        softSkillsColors.removeAt(index);
                      });
                    },
                  );
                }),
              ),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(toolsController, "Tools / Software Known", Icons.language),
                  ),
                  IconButton(
                    icon: Icon(Icons.add_circle, color: Colors.black, size: 35),
                    onPressed: _addTools,
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: List.generate(toolsList.length, (index) {
                  return Chip(
                    label: Text(toolsList[index], style: GoogleFonts.blinker(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),),
                    // backgroundColor: languageColors[index],
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100), // Border radius of 100
                    ),
                    deleteIcon: Icon(Icons.close, color: Colors.white),
                    onDeleted: () {
                      setState(() {
                        toolsList.removeAt(index);
                        languageColors.removeAt(index);
                      });
                    },
                  );
                }),
              ),
              SizedBox(
                height: 20,
              ),
              Text("Experiences", style: GoogleFonts.blinker(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),),
              SizedBox(
                height: 10,
              ),
              TextFormField(
                style: GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
                controller: monthofexperienceContoller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined, color: Colors.black),
                  // hintText: 'Months of Experience',
                  labelText: 'Months of Experience',
                  labelStyle: GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
                  hintStyle: GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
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
              ),
              SizedBox(
                height: 10,
              ),
              _buildTextField(experienceTitleController, "Experience Title", Icons.emoji_events),
              _buildTextField(experienceDescriptionController, "Experience Description", Icons.description),
              IconButton(
                icon: Icon(Icons.add_circle, color: Colors.black, size: 35),
                onPressed: _addExperiences,
              ),

              // Displaying added achievements as chips
              Wrap(
                spacing: 8,
                children: List.generate(experienceList.length, (index) {
                  return Chip(
                    label: Text(experienceList[index]["title"], style: GoogleFonts.blinker(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),),
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                    deleteIcon: Icon(Icons.close, color: Colors.white),
                    onDeleted: () {
                      setState(() {
                        experienceList.removeAt(index);
                      });
                    },
                  );
                }),
              ),
              SizedBox(
                height: 20,
              ),
              Text("Projects", style: GoogleFonts.blinker(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),),
              SizedBox(
                height: 10,
              ),
              TextFormField(
                style: GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
                controller: ProjectCompletedContoller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined, color: Colors.black),
                  // hintText: 'No of Projects Completed',
                  labelText: 'No of Projects Completed',
                  labelStyle: GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
                  hintStyle: GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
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
              ),
              SizedBox(
                height: 10,
              ),
              _buildTextField(projectTitleController, "Project Title", Icons.emoji_events),
              _buildTextField(projectDescriptionController, "Project Description", Icons.description),
              _buildTextField(techStackController, "Tech Used", Icons.description),
              _buildTextField(githubLinkController, "Github Code link", Icons.description),
              _buildTextField(youtubeLinkController, "Youtube Link", Icons.description),
              FittedBox(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      label: Text("Upload Project Image",style: GoogleFonts.blinker(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),),
                      icon: Icon(Icons.image, color: Colors.black, size: 35),
                      onPressed: _pickProjectImage,
                    ),
                    _projectImageFile != null
                        ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_projectImageFile!, height: 100, width: 100, fit: BoxFit.cover))
                        : Container(),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.add_circle, color: Colors.black, size: 35),
                onPressed: _addProjects,
              ),

              // Displaying added achievements as chips
              Wrap(
                spacing: 8,
                children: List.generate(projectsList.length, (index) {
                  return Chip(
                    label: Text(projectsList[index]["title"], style: GoogleFonts.blinker(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),),
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                    deleteIcon: Icon(Icons.close, color: Colors.white),
                    onDeleted: () {
                      setState(() {
                        projectsList.removeAt(index);
                      });
                    },
                  );
                }),
              ),


              SizedBox(
                height: 20,
              ),

              Text("Achievement", style: GoogleFonts.blinker(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),),
              _buildTextField(achievementTitleController, "Achievement Title", Icons.emoji_events),
              _buildTextField(achievementDescriptionController, "Achievement Description", Icons.description),
              FittedBox(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      label: Text("Upload Achievement Image",style: GoogleFonts.blinker(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),),
                      icon: Icon(Icons.image, color: Colors.black, size: 35),
                      onPressed: _pickAchievementImage,
                    ),
                    _achievementImageFile != null
                        ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_achievementImageFile!, height: 100, width: 100, fit: BoxFit.cover))
                        : Container(),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.add_circle, color: Colors.black, size: 35),
                onPressed: _addAchievement,
              ),




              // Displaying added achievements as chips
              Wrap(
                spacing: 8,
                children: List.generate(achievementsList.length, (index) {
                  return Chip(
                    label: Text(achievementsList[index]["title"], style: GoogleFonts.blinker(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),),
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                    deleteIcon: Icon(Icons.close, color: Colors.white),
                    onDeleted: () {
                      setState(() {
                        achievementsList.removeAt(index);
                      });
                    },
                  );
                }),
              ),

              SizedBox(
                height: 20,
              ),

              //Text("Upload Your Resume", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

              FittedBox(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      label: Text("Upload Resume",style: GoogleFonts.blinker(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),),
                      icon: Icon(Icons.picture_as_pdf, color: Colors.black, size: 35),
                      onPressed: _pickResumeFile, // Your function to pick a PDF file
                    ),
                    _resumeFile != null
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child:  Center(
                        child: Text(
                          path.basename(_resumeFile!.path),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.blinker(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                      ),
                    )
                        : Container(),
                  ],
                ),
              ),


              SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LoadingScreen(
                        onFinish: () {
                          saveUserData();
                        },
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrangeAccent, // Background color changed to red
                  foregroundColor: Colors.white, // Text color white for contrast
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 10), // Increased size
                  minimumSize: Size(200, 0), // Explicitly setting width and height
                ),
                child: Text(
                  "Create",
                  style: GoogleFonts.blinker(
                    color: Colors.white, // Set color to white to ensure the gradient is visible
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(
                height: 20,
              ),

            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {TextInputType keyboardType = TextInputType.text, bool isEmail = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        style: GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
        controller: controller,
        keyboardType: keyboardType,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return "This field cannot be empty";
          }
          if (isEmail && !RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,4}\$").hasMatch(value)) {
            return "Enter a valid email address";
          }
          return null;
        },
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: Colors.black),
          //hintText: hint,
          labelText: hint,
          labelStyle: GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
          hintStyle: GoogleFonts.blinker(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black54),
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
      ),
    );
  }
}





