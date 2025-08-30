import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

// Firebase
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _nationalId = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();

  // picker state
  final _imagePicker = ImagePicker();
  XFile? _licenseImage;        // camera image
  PlatformFile? _licenseFile;  // picked file (image/pdf)

  bool _obscure1 = true;
  bool _obscure2 = true;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _nationalId.dispose();
    _pass.dispose();
    _pass2.dispose();
    super.dispose();
  }

  Future<void> _pickLicense() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a Photo'),
              onTap: () => Navigator.pop(context, 'camera'),
            ),
            ListTile(
              leading: const Icon(Icons.upload_file),
              title: const Text('Choose Photo or PDF'),
              onTap: () => Navigator.pop(context, 'file'),
            ),
            if (_licenseImage != null || _licenseFile != null)
              ListTile(
                leading: const Icon(Icons.delete_forever),
                title: const Text('Delete file'),
                onTap: () => Navigator.pop(context, 'remove'),
              ),
          ],
        ),
      ),
    );

    if (!mounted || action == null) return;

    if (action == 'camera') {
      final img = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (img != null) {
        setState(() {
          _licenseImage = img;
          _licenseFile = null;
        });
      }
    } else if (action == 'file') {
      final res = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
        withData: true,
      );
      if (res != null && res.files.isNotEmpty) {
        setState(() {
          _licenseFile = res.files.first;
          _licenseImage = null;
        });
      }
    } else if (action == 'remove') {
      setState(() {
        _licenseImage = null;
        _licenseFile = null;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      // 1) Create the user
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _email.text.trim(),
        password: _pass.text,
      );

      // 2) Optional profile info
      await cred.user?.updateDisplayName(_name.text.trim());

      // 3) Upload license to Firebase Storage if selected
      if (_licenseImage != null || _licenseFile?.path != null) {
        final uid = cred.user!.uid;
        final fileName = _licenseImage != null
            ? p.basename(_licenseImage!.path)
            : (_licenseFile!.name);
        final ref = FirebaseStorage.instance.ref('licenses/$uid/$fileName');

        if (_licenseImage != null) {
          await ref.putFile(File(_licenseImage!.path));
        } else if (_licenseFile!.path != null) {
          await ref.putFile(File(_licenseFile!.path!));
        }
        // final url = await ref.getDownloadURL(); // if needed later
      }

      // 4) Send verification email automatically
      await cred.user?.sendEmailVerification();

      if (!mounted) return;
      // 5) Navigate to verify screen
      context.go('/verify');
    } on FirebaseAuthException catch (e) {
      final msg = switch (e.code) {
        'email-already-in-use' => 'Email already in use.',
        'invalid-email'        => 'Invalid email.',
        'weak-password'        => 'Weak password.',
        _                      => 'Signup failed: ${e.code}',
      };
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const yellow = Color(0xFFF2DA77);

    InputDecoration deco(String hint, {Widget? suffix}) => InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
          suffixIcon: suffix,
        );

    return Scaffold(
      backgroundColor: yellow,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header image + curved yellow
              SizedBox(
                height: 260,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset('assets/images/login_header.jpg',
                        fit: BoxFit.cover),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        height: 70,
                        decoration: const BoxDecoration(
                          color: yellow,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(120),
                            topRight: Radius.circular(120),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Create Account',
                        textAlign: TextAlign.center,
                        style:
                            TextStyle(fontSize: 36, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Join us today and start our journey',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 20),

                      // Full name
                      TextFormField(
                        controller: _name,
                        decoration: deco('Full Name'),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),

                      // Email
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: deco('Email Address'),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Required';
                          final ok = RegExp(r'.+@.+\..+').hasMatch(v);
                          return ok ? null : 'Enter a valid email';
                        },
                      ),
                      const SizedBox(height: 12),

                      // Password
                      TextFormField(
                        controller: _pass,
                        obscureText: _obscure1,
                        decoration: deco(
                          'Password',
                          suffix: IconButton(
                            onPressed: () =>
                                setState(() => _obscure1 = !_obscure1),
                            icon: Icon(
                                _obscure1 ? Icons.visibility_off : Icons.visibility),
                          ),
                        ),
                        validator: (v) =>
                            v != null && v.length >= 6 ? null : 'Min 6 chars',
                      ),
                      const SizedBox(height: 12),

                      // Confirm Password
                      TextFormField(
                        controller: _pass2,
                        obscureText: _obscure2,
                        decoration: deco(
                          'Confirm Password',
                          suffix: IconButton(
                            onPressed: () =>
                                setState(() => _obscure2 = !_obscure2),
                            icon: Icon(
                                _obscure2 ? Icons.visibility_off : Icons.visibility),
                          ),
                        ),
                        validator: (v) =>
                            v == _pass.text ? null : 'Passwords do not match',
                      ),
                      const SizedBox(height: 12),

                      // Phone
                      TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        decoration: deco('Phone Number'),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),

                      // National ID
                      TextFormField(
                        controller: _nationalId,
                        decoration: deco('National ID'),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),

                      // Upload car license (picker)
                      InkWell(
                        onTap: _pickLicense,
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: Colors.black45, width: 1),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.upload_rounded,
                                  color: Colors.black54),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  (_licenseImage != null || _licenseFile != null)
                                      ?'choosen : ' +
                                          (_licenseImage != null
                                              ? p.basename(_licenseImage!.path)
                                              : (_licenseFile?.name ?? 'ملف'))
                                      : 'Upload car license',
                                  style: const TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.w600),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.edit,
                                  size: 18, color: Colors.black45),
                            ],
                          ),
                        ),
                      ),

                      // Optional preview
                      if (_licenseImage != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              File(_licenseImage!.path),
                              height: 120,
                              fit: BoxFit.cover,
                            ),
                          ),
                        )
                      else if (_licenseFile != null &&
                          (_licenseFile!.extension?.toLowerCase() != 'pdf'))
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: _licenseFile!.bytes != null
                              ? Image.memory(
                                  _licenseFile!.bytes!,
                                  height: 120,
                                  fit: BoxFit.cover,
                                )
                              : (_licenseFile!.path != null
                                  ? Image.file(
                                      File(_licenseFile!.path!),
                                      height: 120,
                                      fit: BoxFit.cover,
                                    )
                                  : const SizedBox()),
                        )
                      else if (_licenseFile != null &&
                          _licenseFile!.extension?.toLowerCase() == 'pdf')
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            children: [
                              const Icon(Icons.picture_as_pdf, size: 28),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _licenseFile!.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 18),

                      // Sign Up button
                      SizedBox(
                        height: 56,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F1113),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            elevation: 4,
                          ),
                          onPressed: _loading ? null : _submit,
                          child: _loading
                              ? const CircularProgressIndicator()
                              : const Text(
                                  'Sign Up',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Already have account? Sign In
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Already have an account? '),
                          GestureDetector(
                            onTap: () => context.go('/signin'),
                            child: const Text(
                              'Sign In',
                              style: TextStyle(
                                color: Color(0xFF5B5CE2),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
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
  }
}
