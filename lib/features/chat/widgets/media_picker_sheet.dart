import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

/// Media picker bottom sheet for images, PDFs, and AI generation
class MediaPickerSheet extends StatelessWidget {
  final Function(String) onImageSelected;
  final Function(String) onPdfSelected;
  final VoidCallback onGenerateImage;

  const MediaPickerSheet({
    super.key,
    required this.onImageSelected,
    required this.onPdfSelected,
    required this.onGenerateImage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Title
          const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.add_photo_alternate, color: Colors.amber),
                SizedBox(width: 8),
                Text(
                  'Share Media',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          
          // Options
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                // Image option
                _buildOptionTile(
                  icon: Icons.image,
                  title: 'Photo / Image',
                  subtitle: 'Analyze image with AI',
                  onTap: () => onImageSelected('placeholder'),
                  color: Colors.blue,
                ),
                
                // PDF option
                _buildOptionTile(
                  icon: Icons.picture_as_pdf,
                  title: 'Document / PDF',
                  subtitle: 'Summarize or improve with AI',
                  onTap: () => onPdfSelected('placeholder'),
                  color: Colors.red,
                ),
                
                const Divider(),
                
                // AI Image generation
                _buildOptionTile(
                  icon: Icons.auto_awesome,
                  title: 'Generate Image',
                  subtitle: 'Create image from text (AI)',
                  onTap: onGenerateImage,
                  color: Colors.amber,
                  isHighlighted: true,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color color,
    bool isHighlighted = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isHighlighted ? color.withValues(alpha: 0.1) : Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: isHighlighted ? Border.all(color: color.withValues(alpha: 0.3)) : null,
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
        onTap: onTap,
      ),
    );
  }
}