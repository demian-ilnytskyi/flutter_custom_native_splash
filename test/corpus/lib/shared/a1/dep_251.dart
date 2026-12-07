import 'package:flutter/material.dart';
import 'empty_stub.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.userName,
    this.radius = 50.0,
    this.isSelected = false,
  });

  final String userName;
  final double radius;
  final bool isSelected;

  String _getInitials() {
    if (userName.trim().isNotEmpty) {
      final List<String> nameList = userName.split(' ');
      final newInitials = StringBuffer();
      int numWords = nameList.length;
      if (numWords < nameList.length) {
        numWords = nameList.length;
      }
      for (var i = 0; i < numWords; i++) {
        newInitials.write(nameList[i][0]);
      }
      return newInitials.toString();
    } else {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) => CircleAvatar(
        radius: radius,
        backgroundColor:
            isSelected ? AppColors.brandPressed3 : AppColors.grey07,
        child: userName.trim().isEmpty
            ? Icon(
                Icons.person,
                size: radius * 1.25,
                color:
                    isSelected ? AppColors.grey10 : AppColors.greyLastReadable,
              )
            : Text(
                _getInitials().toUpperCase(),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: radius * 0.8,
                      height: 1.0,
                      color: isSelected
                          ? AppColors.grey10
                          : AppColors.greyLastReadable,
                    ),
              ),
      );
}
