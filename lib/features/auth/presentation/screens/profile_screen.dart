import 'package:auth_flow_app/core/di/injection_container.dart';
import 'package:auth_flow_app/features/auth/presentation/bloc/profile/profile_bloc.dart';
import 'package:auth_flow_app/features/auth/presentation/bloc/profile/profile_event.dart';
import 'package:auth_flow_app/features/auth/presentation/bloc/profile/profile_state.dart';
import 'package:auth_flow_app/features/auth/presentation/bloc/session/session_bloc.dart';
import 'package:auth_flow_app/features/auth/presentation/bloc/session/session_event.dart';
import 'package:auth_flow_app/features/auth/presentation/bloc/session/session_state.dart';
import 'package:auth_flow_app/features/auth/presentation/components/profile_form.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (context) => sl<ProfileBloc>(), child: const ProfileView());
  }
}

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _displayNameController;
  late TextEditingController _photoUrlController;

  @override
  void initState() {
    super.initState();
    final sessionState = context.read<SessionBloc>().state;
    String initialName = '';
    String initialPhoto = '';

    if (sessionState is Authenticated) {
      initialName = sessionState.user.displayName ?? '';
      initialPhoto = sessionState.user.photoUrl ?? '';
    }

    _displayNameController = TextEditingController(text: initialName);
    _photoUrlController = TextEditingController(text: initialPhoto);
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  void _onImagePicked(String path) {
    setState(() {
      _photoUrlController.text = path;
    });
    context.read<ProfileBloc>().add(UploadProfilePictureEvent(filePath: path));
  }

  void _onSavePressed() {
    if (_formKey.currentState!.validate()) {
      context.read<ProfileBloc>().add(
        UpdateProfileEvent(
          displayName: _displayNameController.text.trim(),
          photoUrl: _photoUrlController.text.trim().isNotEmpty ? _photoUrlController.text.trim() : null,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: BlocListener<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.red));
          } else if (state is ProfilePictureUploaded) {
            setState(() {
              _photoUrlController.text = state.photoUrl;
            });
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Profile picture updated!'), backgroundColor: Colors.green));
            context.read<SessionBloc>().add(const CheckAuthStatusEvent());
          } else if (state is ProfileUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile updated successfully!'), backgroundColor: Colors.green),
            );
            context.read<SessionBloc>().add(const CheckAuthStatusEvent());
            Navigator.of(context).pop();
          }
        },
        child: BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, state) {
            if (state is ProfileLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ProfileForm(
                formKey: _formKey,
                displayNameController: _displayNameController,
                photoUrlController: _photoUrlController,
                onImagePicked: _onImagePicked,
                onSavePressed: _onSavePressed,
              ),
            );
          },
        ),
      ),
    );
  }
}
