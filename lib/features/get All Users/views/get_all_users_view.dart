import 'package:chatapp2/features/Home/views/chat_view.dart';
import 'package:chatapp2/features/get All Users/cubit/get_all_users_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class GetAllUsersView extends StatefulWidget {
  const GetAllUsersView({super.key});
  static String routeName = 'GetAllUsersView';
  @override
  State<GetAllUsersView> createState() => _GetAllUsersViewState();
}

class _GetAllUsersViewState extends State<GetAllUsersView> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _filteredUsers = [];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterUsers(String query, List<dynamic> allUsers) {
    setState(() {
      if (query.isEmpty) {
        _filteredUsers = allUsers;
      } else {
        _filteredUsers = allUsers.where((user) {
          final name = user.name.toLowerCase();
          final searchLower = query.toLowerCase();
          return name.contains(searchLower);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetAllUsersCubit()..getAllUsers(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('All Users'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ),
        body: BlocBuilder<GetAllUsersCubit, GetAllUsersState>(
          builder: (context, state) {
            if (state is GetAllUsersSuccess) {
           
              if (_filteredUsers.isEmpty) {
                _filteredUsers = state.usersList;
              }

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search by name...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                      ),
                      onChanged: (value) => _filterUsers(value, state.usersList),
                    ),
                  ),
                  Expanded(
                    child: _filteredUsers.isEmpty
                        ? const Center(
                            child: Text(
                              'No users found',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: _filteredUsers.length,
                            itemBuilder: (context, index) {
                              return ListTile(
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    ChatView.routeName,
                                    arguments: _filteredUsers[index],
                                  );
                                },
                                leading: CircleAvatar(
                                  radius: 25,
                                  backgroundImage: NetworkImage(
                                    _filteredUsers[index].image!,
                                  ),
                                ),
                                title: Text(_filteredUsers[index].name),
                                subtitle: Text(_filteredUsers[index].position),
                              );
                            },
                          ),
                  ),
                ],
              );
            } else if (state is GetAllUsersLoading) {
              return const Center(child: CircularProgressIndicator());
            } else {
              return const Center(child: Text('Error'));
            }
          },
        ),
      ),
    );
  }
}