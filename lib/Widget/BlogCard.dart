import 'package:flutter/material.dart';

class BlogCard extends StatelessWidget {
  final String title, description, imageUrl, date, createdBy;
  final List<String> tags;

  BlogCard({
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.date,
    required this.tags,
    required this.createdBy,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          imageUrl.isNotEmpty
              ? Image.network(
            imageUrl,
            fit: BoxFit.cover,
            width: double.infinity,
            height: 200,
            errorBuilder: (context, error, stackTrace) => Container(
              height: 200,
              color: Colors.grey[300],
              child: Center(child: Text("Image not available")),
            ),
          )
              : Container(
            height: 200,
            color: Colors.grey[300],
            child: Center(child: Text("No image")),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date, style: TextStyle(color: Colors.grey)),
                SizedBox(height: 5),
                Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,color: Colors.redAccent)),
                SizedBox(height: 5),
                Text(description, maxLines: 10, overflow: TextOverflow.ellipsis,style: TextStyle(color: Colors.black),),
                SizedBox(height: 5),
                Text("Created by: $createdBy", style: TextStyle(fontSize: 12, color: Colors.blue)), // ✅ Show creator email
              ],
            ),
          )
        ],
      ),
    );
  }
}
