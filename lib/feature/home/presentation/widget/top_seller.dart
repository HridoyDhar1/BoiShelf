import 'package:flutter/material.dart';
import '../../data/model/seller_model.dart'; // adjust path as needed

class TopSeller extends StatelessWidget {
  final List<SellerModel> sellers;

  const TopSeller({super.key, required this.sellers});

  @override
  Widget build(BuildContext context) {
    if (sellers.isEmpty) {
      return const SizedBox(
        height: 80,
        child: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: sellers.length,
        itemBuilder: (context, index) {
          final seller = sellers[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 35,
                  backgroundImage: seller.avatarPath.isEmpty
                      ? const AssetImage('assets/images/placeholder.png')
                      : (seller.avatarPath.startsWith('http')
                            ? NetworkImage(seller.avatarPath) as ImageProvider
                            : AssetImage(seller.avatarPath)),
                ),
                const SizedBox(width: 12),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      seller.name,
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${seller.booksCount} book${seller.booksCount != 1 ? 's' : ''}',
                      style: const TextStyle(fontSize: 15, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
