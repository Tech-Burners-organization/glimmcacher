import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:glimmcatcher/UI/Screen/Home/controller/profile_update_controller.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:glimmcatcher/UI/Utils/app_colors.dart';
import 'package:glimmcatcher/UI/Utils/asset_path.dart';
import 'package:glimmcatcher/UI/service/user_service.dart';

class ProfileUpdateScreen extends GetView<ProfileUpdateController> {
  const ProfileUpdateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize controller if not already done
    Get.put(ProfileUpdateController());

    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Edit profile',
            style: GoogleFonts.urbanist(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: SizedBox(
          height: height,
          child: Padding(
            padding: EdgeInsets.all(height / 58),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildProfileImage(height),
                  SizedBox(height: height / 200),
                  _buildForm(height, width),
                  SizedBox(height: height / 7),
                  _buildUpdateButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileImage(double height) {
    String userInitials = UserService.getUserInitials();
    bool hasUserData = UserService.hasUserData();

    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: height / 8,
            height: height / 8,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: AppColors.gradiantColors,
              ),
              shape: BoxShape.circle,
            ),
            child: Obx(() => _buildImageWidget(height, userInitials, hasUserData)),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(
                onPressed: controller.showImagePickerDialog,
                icon: const Icon(Icons.camera_alt_outlined, color: Colors.green),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageWidget(double height, String initials, bool hasUserData) {
    // Priority: picked image > network image > fallback
    if (controller.image.value != null) {
      return ClipOval(
        child: Image.file(
          controller.image.value!,
          width: height / 8,
          height: height / 8,
          fit: BoxFit.cover,
        ),
      );
    } else if (controller.networkImageUrl.value != null &&
        controller.networkImageUrl.value!.isNotEmpty) {
      print('Displaying network image: ${controller.networkImageUrl.value}');
      return ClipOval(
        child: CachedNetworkImage(
          imageUrl: controller.networkImageUrl.value!,
          width: height / 8,
          height: height / 8,
          fit: BoxFit.cover,
          placeholder: (context, url) => const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          errorWidget: (context, url, error) {
            print('Error loading image: $error');
            return _buildFallbackWidget(height, initials, hasUserData);
          },
        ),
      );
    } else {
      return _buildFallbackWidget(height, initials, hasUserData);
    }
  }

  Widget _buildFallbackWidget(double height, String initials, bool hasUserData) {
    return hasUserData
        ? Center(
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontSize: height / 32,
          fontWeight: FontWeight.bold,
        ),
      ),
    )
        : Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        image: DecorationImage(
          image: AssetImage(AssetPath.aiGenerate),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildForm(double height, double width) {
    return Form(
      key: controller.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel('Full Name', height),
          TextFormField(
            controller: controller.nameController,
            validator: controller.validateName,
            decoration: const InputDecoration(hintText: 'Enter your name'),
          ),
          SizedBox(height: height / 100),
          _buildLabel('Email address', height),
          TextFormField(
            controller: controller.emailController,
            readOnly: true,
            validator: controller.validateEmail,
            decoration: const InputDecoration(hintText: 'example@gmail.com'),
          ),
          SizedBox(height: height / 100),
          _buildLabel('Phone Number', height),
          IntlPhoneField(
            readOnly: true,
            controller: controller.phoneController,
            initialCountryCode: controller.getInitialCountryCode(),
            onChanged: (phone) => controller.onPhoneChanged(phone.number, phone.countryCode),
          ),
          _buildLabel('Gender', height),
          Obx(() => DropdownButtonFormField<String>(
            value: controller.selectedGender.value,
            decoration: const InputDecoration(hintText: 'Select gender'),
            items: ['Male', 'Female'].map((gender) {
              return DropdownMenuItem(value: gender, child: Text(gender));
            }).toList(),
            onChanged: controller.onGenderChanged,
            validator: controller.validateGender,
          )),
        ],
      ),
    );
  }

  Widget _buildLabel(String label, double height) {
    return Text(
      label,
      style: TextStyle(fontSize: height / 50, color: Colors.black),
    );
  }

  Widget _buildUpdateButton() {
    return Obx(() => ElevatedButton(
      onPressed: controller.isLoading.value ? null : controller.updateProfile,
      child: controller.isLoading.value
          ? const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      )
          : const Text('Update'),
    ));
  }
}