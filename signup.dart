import 'package:event_management_app/constants/colors.dart';
import 'package:event_management_app/containers/custom_inpot_form.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../auth.dart';
import 'login.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage ({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(
              height: 80,
            ),
            const Text("Sign Up", style: TextStyle(color: kLightGreen, fontSize: 32, fontWeight: FontWeight.w800 ),),
            const SizedBox(
              height: 8,
            ),
            CustomInputForm(controller: _nameController, icon: Icons.person, label: "Name", hint: "Enter your Full Name"),
            const SizedBox(
              height: 8,
            ),
            CustomInputForm(controller: _emailController, icon: Icons.email_outlined, label: "Email", hint: "Enter your Email"),
            const SizedBox(
              height: 8,
            ),
            CustomInputForm(obscureText: true, controller: _passwordController, icon: Icons.lock_outlined, label: "Password", hint: "Enter your Password"),
            const SizedBox(
              height: 8,
            ),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  createUser(_nameController.text, _emailController.text,
                      _passwordController.text)
                      .then((value) {
                    if (value == "success") {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Account Created")));
                      Future.delayed(
                          Duration(seconds: 2),
                              () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => LoginPage())));
                    } else {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(value)));
                    }
                  });
                },
                style: ElevatedButton.styleFrom(  // Change from OutlinedButton to ElevatedButton
                  foregroundColor: kLightGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text("Sign Up"),
              ),
            ),
            SizedBox(
              height: 8,
            ),
            GestureDetector(
              onTap:() => Navigator.pop(context),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Already have a account? ",
                    style: TextStyle(color: kLightGreen, fontSize: 16, fontWeight: FontWeight.w300),),
                  SizedBox(
                    width: 4,
                  ),
                  Text(" Log in",
                    style: TextStyle(color: kLightGreen, fontSize: 16, fontWeight: FontWeight.w600),),
                ],

              ),
            )
          ],
        ),
      ),
    );
  }
}
