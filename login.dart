import 'package:event_management_app/constants/colors.dart';
import 'package:event_management_app/containers/custom_inpot_form.dart';
import 'package:event_management_app/views/signup.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../auth.dart';
import 'Homepage.dart';

class LoginPage extends StatefulWidget {
  const LoginPage ({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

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
            const Text("Login", style: TextStyle(color: kLightGreen, fontSize: 32, fontWeight: FontWeight.w800 ),),
            const SizedBox(
              height: 8,
            ),
            CustomInputForm(controller: _emailController, icon: Icons.email_outlined, label: "Email", hint: "Enter your Email"),
            const SizedBox(
              height: 8,
            ),
            CustomInputForm(controller: _passwordController, icon: Icons.lock_outlined, label: "Password", hint: "Enter your Password"),
            const SizedBox(
              height: 8,
            ),
            const Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text("Forget Password", style: TextStyle(color: kLightGreen, fontSize: 16, fontWeight: FontWeight.w300 ),)
              ],
            ),
            const SizedBox(
              height: 8,
            ),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
              onPressed: () {
                loginUser(_emailController.text, _passwordController.text)
                    .then((value) {
                  if (value) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Login Successful !!!")));

                    Future.delayed(
                        Duration(seconds: 2),
                            () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => Homepage())));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Login Failed Try Again.")));
                  }
                });
              },
              style: ElevatedButton.styleFrom(  // Change from OutlinedButton to ElevatedButton
                foregroundColor: kLightGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text("Login"),
            ),
            ),
            SizedBox(
              height: 8,
            ),
            GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (context) => SignUpPage())),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Create New Account ? ",
                  style: TextStyle(color: kLightGreen, fontSize: 16, fontWeight: FontWeight.w300),),
                  SizedBox(
                    width: 4,
                  ),
                  Text("Sign Up",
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
