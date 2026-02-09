import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../Widget/BlogCard.dart';
import 'BlogAdd.dart';

import 'BlogUpdate.dart';

class BlogListScreen extends StatefulWidget {
  @override
  State<BlogListScreen> createState() => _BlogListScreenState();
}

class _BlogListScreenState extends State<BlogListScreen> {
  final CollectionReference blogs =
      FirebaseFirestore.instance.collection('blogs');
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String email = "";
  void _fetchUserEmail() async {
    User? user = _auth.currentUser;
    email = user?.email.toString() ?? "";
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("User not logged in")),
      );
      return;
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    _fetchUserEmail();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(email),
        backgroundColor: Colors.cyan,
      ),
      body: StreamBuilder(
        stream: blogs.snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text("No blog posts available"));
          }
          var blogDocs = snapshot.data!.docs;

          return ListView(
            children: blogDocs.map((blog) {
              String formattedDate = "No Date";
              if (blog['date'] != null) {
                try {
                  DateTime date = DateTime.parse(blog['date']);
                  formattedDate =
                      DateFormat('dd MMM yyyy, hh:mm a').format(date);
                } catch (e) {
                  formattedDate = "Invalid Date";
                }
              }

              return Card(
                margin: EdgeInsets.all(10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 5,
                shadowColor: Colors.black54,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      BlogCard(
                        title: blog['title'] ?? "No Title",
                        description: blog['description'] ?? "No Description",
                        imageUrl: blog['imageUrl'] ?? "",
                        date: formattedDate,
                        tags: blog['tags'] != null
                            ? List<String>.from(blog['tags'])
                            : [],
                        createdBy: blog.data().toString().contains('createdBy')
                            ? blog['createdBy']
                            : "Unknown",
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton(
                            onPressed: () async {
                              await blogs.doc(blog.id).delete();
                            },
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red),
                            child: Text("Delete"),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              if (blog['createdBy'].toString() == email) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => EditBlogScreen(
                                      blogId: blog.id,
                                      initialTitle: blog['title'] ?? "No Title",
                                      initialDescription: blog['description'] ??
                                          "No Description",
                                      initialImageUrl: blog['imageUrl'] ?? "",
                                    ),
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(
                                          "You have not created the post so you cannot update the post")),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue),
                            child: Text("Update"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddBlogScreen()),
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
