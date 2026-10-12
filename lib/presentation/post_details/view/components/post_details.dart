part of "../post_details_view.dart";

Widget _buildPostContent(Post post) {
    return SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Chip(
                        label: Text("Post ID: ${post.postId}"),
                        backgroundColor: Colors.blue.shade100,
                        ),
                      const Spacer(),
                        Chip(
                        label: Text("ID number: ${post.id}"),
                        backgroundColor: Colors.green.shade100,
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Text(post.name, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),),
                   const Divider(height: 32),
                  Text(post.email, style: TextStyle(fontSize: 20, height: 1.5)),
                   const Divider(height: 32),
                  Text(post.body, style: TextStyle(fontSize: 15, height: 2)),
                ],
              ),
              ),
          ),
        ),
      );
    }