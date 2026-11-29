import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Auth/controller/signup_controller.dart';
import 'package:glimmcatcher/UI/Widgets/gradiant_linear_button.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

class SignUpTabBar extends GetView<SignUpController> {
  const SignUpTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return Padding(
      padding: EdgeInsets.all(height / 58),
      child: Form(
        key: controller.formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel('Full Name', height),
            _buildTextFormField(
              controller: controller.fullNameController,
              hint: 'full name',
              validator: (value) => value!.isEmpty ? 'Enter full name' : null,
            ),
            _space(height),
            _buildLabel('Email', height),
            _buildTextFormField(
              controller: controller.emailController,
              hint: 'example@gmail.com',
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value!.isEmpty) return 'Enter email';
                if (!EmailValidator.validate(value)) return 'Enter a valid email';
                return null;
              },
            ),
            _space(height),
            _buildLabel('Gender', height),
            Obx(() => DropdownButtonFormField<String>(
              value: controller.selectedGender.value.isEmpty
                  ? null
                  : controller.selectedGender.value,
              items: ['Male', 'Female'].map((gender) {
                return DropdownMenuItem(
                  value: gender,
                  child: Text(gender, style: TextStyle(fontSize: height / 50)),
                );
              }).toList(),
              onChanged: controller.setGender,
              validator: (value) => (value == null || value.isEmpty) ? 'Select gender' : null,
              decoration: InputDecoration(
                hintText: 'Gender',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            )),
            _space(height),
            _buildLabel('Phone Number', height),
            IntlPhoneField(
              controller: controller.phoneController,
              decoration: InputDecoration(
                hintText: '(+880) 1731-25',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              initialCountryCode: 'BD',
              onChanged: (phone) {
                controller.setPhoneNumber(phone.number, phone.countryCode);
              },
              validator: (phone) {
                if (phone == null || phone.number.isEmpty) {
                  return 'Enter phone number';
                }
                return null;
              },
            ),
            _space(height),
            _buildLabel('Set Password', height),
            Obx(() => TextFormField(
              controller: controller.passwordController,
              obscureText: controller.obscurePassword.value,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Enter password';
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
              decoration: InputDecoration(
                hintText: '***********',
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.obscurePassword.value ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey,
                  ),
                  onPressed: controller.togglePasswordVisibility,
                ),
              ),
            )),
            _space(height),
            _buildLabel('Confirm Password', height),
            Obx(() => TextFormField(
              controller: controller.confirmPasswordController,
              obscureText: controller.obscureConfirmPassword.value,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Enter confirm password';
                }
                if (value != controller.passwordController.text) {
                  return 'Passwords do not match';
                }
                return null;
              },
              decoration: InputDecoration(
                hintText: '***********',
                suffixIcon: IconButton(
                  icon: Icon(
                    controller.obscureConfirmPassword.value ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey,
                  ),
                  onPressed: controller.toggleConfirmPasswordVisibility,
                ),
              ),
            )),
            const SizedBox(height: 16),
            Obx(() => GradientElevatedButton(
              onPressed: () {
                if (!controller.isLoading.value) {
                  controller.handleRegistration();
                }
              },
              text: controller.isLoading.value ? 'Registering...' : 'Register',
              isRowButton: false,
            )),
            SizedBox(height: height / 1.5),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text, double height) {
    return Text(
      text,
      style: TextStyle(
        color: const Color.fromARGB(255, 137, 136, 136),
        fontSize: height / 50,
      ),
    );
  }

  Widget _buildTextFormField({
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    TextEditingController? controller,
  }) {
    return TextFormField(
      controller: controller,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey),
      ),
    );
  }

  SizedBox _space(double height) => SizedBox(height: height / 100);
}