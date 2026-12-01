import 'package:flutter/material.dart';
import '../theme/tiabi_theme.dart';

class ChefCard extends StatelessWidget {
  final String name;
  final bool isVerified;
  final String phone;
  final String duration;
  final String priceDa;
  final String location;
  final String avatarUrl;
  final VoidCallback onViewProfile;
  final VoidCallback onSendRequest;

  const ChefCard({
    super.key,
    required this.name,
    this.isVerified = false,
    required this.phone,
    required this.duration,
    required this.priceDa,
    required this.location,
    required this.avatarUrl,
    required this.onViewProfile,
    required this.onSendRequest,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 82,
                  height: 82,
                  child: avatarUrl.isEmpty
                      ? Container(
                          color: const Color(0xFFF3F4F6),
                          child: const Icon(Icons.person, size: 36, color: Color(0xFF9CA3AF)),
                        )
                      : Image.network(
                          avatarUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: const Color(0xFFF3F4F6),
                            child: const Icon(Icons.person, size: 36, color: Color(0xFF9CA3AF)),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: TiabiColors.inkText,
                            ),
                          ),
                        ),
                        if (isVerified) ...[
                          const SizedBox(width: 5),
                          const Icon(Icons.verified, size: 16, color: TiabiColors.forestGreen),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(Icons.phone, size: 12, color: TiabiColors.mutedText),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            phone,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 11.5, color: TiabiColors.mutedText),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    IntrinsicHeight(
                      child: Row(
                        children: [
                          Expanded(child: _StatCol(icon: Icons.access_time, label: duration)),
                          const VerticalDivider(width: 10, thickness: 1, color: TiabiColors.borderGrey),
                          Expanded(child: _StatCol(icon: Icons.shopping_bag_outlined, label: priceDa)),
                          const VerticalDivider(width: 10, thickness: 1, color: TiabiColors.borderGrey),
                          Expanded(child: _StatCol(icon: Icons.location_on_outlined, label: location)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 36,
                  child: OutlinedButton(
                    onPressed: onViewProfile,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF1F2937),
                      side: const BorderSide(color: TiabiColors.forestGreen),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: const Text('View Profile', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 36,
                  child: ElevatedButton(
                    onPressed: onSendRequest,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: TiabiColors.forestGreen,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: const Text('Send Request', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCol extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StatCol({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: TiabiColors.forestGreen),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 10.5, color: Color(0xFF4B5563)),
        ),
      ],
    );
  }
}
