import 'package:flutter/material.dart';

import '../../rooms/models/room_models.dart';
import '../models/contract_models.dart';

class ContractDocumentPreview extends StatelessWidget {
  const ContractDocumentPreview({
    super.key,
    required this.detail,
    this.noticeDays = 30,
  });

  final ContractDetail detail;
  final int noticeDays;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final furnitureText = detail.furnitures.isEmpty
        ? 'Không có'
        : detail.furnitures
              .map((item) => '${item.name} (${item.quantity})')
              .join(', ');
    final occupantCount = detail.occupants.isEmpty
        ? 1
        : detail.occupants.length;
    final durationMonths = _monthsBetween(detail.startDate, detail.endDate);
    final today = formatContractDate(toApiDate(DateTime.now()));

    return Card(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
        child: DefaultTextStyle(
          style: theme.textTheme.bodySmall!.copyWith(
            color: const Color(0xFF1F2937),
            height: 1.55,
            fontSize: 12.5,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'CỘNG HÒA XÃ HỘI CHỦ NGHĨA VIỆT NAM',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
              Text(
                'Độc lập - Tự do - Hạnh phúc',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  width: 140,
                  height: 1,
                  color: const Color(0xFF94A3B8),
                ),
              ),
              Text(
                'HỢP ĐỒNG THUÊ PHÒNG TRỌ',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(
                      text: 'Hôm nay, ngày ',
                    ),
                    TextSpan(
                      text: today,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: ', tại địa chỉ '),
                    TextSpan(
                      text: _dash(detail.propertyAddress),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: ', các Bên gồm:'),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _ArticleTitle('Bên cho thuê (Bên A)'),
              _Line('Họ và tên', detail.landlordName),
              _Line('Số điện thoại', detail.landlordPhone),
              _Line(
                'CCCD so',
                '${_dash(detail.landlordIdentityNo)}    Cơ quan cấp: Cục CSQLHC',
              ),
              _Line('Nơi ĐKTT', detail.landlordAddress),
              const SizedBox(height: 12),
              _ArticleTitle('Bên thuê (Bên B)'),
              _Line('Họ và tên', detail.tenantName),
              _Line('Số điện thoại', detail.tenantPhone),
              _Line(
                'CCCD so',
                '${_dash(detail.tenantIdentityNo)}    Ngày sinh: ${formatContractDate(detail.tenantDateOfBirth)}    Cơ quan cấp: Cục CSQLHC',
              ),
              _Line('Nơi ĐKTT', detail.tenantAddress),
              const SizedBox(height: 10),
              const Text(
                'Bên A và Bên B sau đây gọi chung là "Hai Bên" hoặc "Các Bên".',
              ),
              const Text(
                'Sau khi thảo luận, Hai bên thống nhất đi đến ký kết hợp đồng thuê phòng với các điều khoản và điều kiện dưới đây:',
              ),
              const SizedBox(height: 12),
              _ArticleTitle(
                'Điều 1. Phòng thuê ở và các tài sản cho thuê kèm theo',
              ),
              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(
                      text:
                          '1. Bên A đồng ý cho Bên B thuê và Bên B cũng đồng ý thuê một phòng số ',
                    ),
                    TextSpan(
                      text: detail.roomName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: ' tại địa chỉ '),
                    TextSpan(
                      text: _dash(detail.propertyAddress),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: '.'),
                  ],
                ),
              ),
              _Bullet('Nội thất bao gồm: $furnitureText'),
              _Bullet('Số người ở: $occupantCount người'),
              const SizedBox(height: 10),
              _ArticleTitle('Điều 2. Bàn giao và thời hạn thuê'),
              _Bullet(
                'Hợp đồng thuê phòng là $durationMonths tháng. Kể từ ngày ${formatContractDate(detail.startDate)} đến ngày ${formatContractDate(detail.endDate)}.',
              ),
              _Bullet(
                'Hết thời hạn nếu muốn trả phòng thì phải báo trước ít nhất $noticeDays ngày.',
              ),
              const _Bullet(
                'Trường hợp chấm dứt trước hợp đồng thì sẽ mất tiền cọc.',
              ),
              const SizedBox(height: 10),
              _ArticleTitle('Điều 3. Tiền thuê phòng và tiền cọc'),
              _Bullet(
                'Giá tiền thuê phòng là: ${_money(detail.rentPrice)}/tháng.',
              ),
              _Bullet('Tiền cọc: ${_money(detail.depositAmount)}.'),
              const _Bullet(
                'Tiền đặt cọc của Bên B sẽ không được dùng để thanh toán tiền thuê. Nếu Bên B vi phạm hợp đồng làm phát sinh thiệt hại cho Bên A thì Bên A có quyền khấu trừ tiền đặt cọc để bù đắp các chi phí khắc phục thiệt hại phát sinh.',
              ),
              _Bullet(
                'Tiền thuê phòng Bên B thanh toán cho Bên A vào ngày ${detail.billingDay} hàng tháng. Chậm nhất ngày 10 hàng tháng phải thanh toán cho Bên A.',
              ),
              const _Bullet(
                'Vào thời điểm kết thúc thời hạn thuê Bên A sẽ hoàn lại cho Bên B số tiền đặt cọc sau khi đã khấu trừ khoản tiền chi phí để khắc phục thiệt hại (nếu có).',
              ),
              for (final fee in detail.feeSettings)
                _Bullet(_feeLine(fee)),
              const SizedBox(height: 10),
              _ArticleTitle(
                'Điều 4. Trách nhiệm và nghĩa vụ của các bên cho thuê phòng',
              ),
              const Text(
                '* Trách nhiệm và nghĩa vụ của Bên Cho Thuê:',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const _Bullet(
                'Bàn giao diện tích thuê, tài sản trong phòng cho Bên B theo đúng thời gian quy định trong hợp đồng.',
              ),
              const _Bullet(
                'Đảm bảo cho Bên B thực hiện quyền sử dụng diện tích thuê một cách độc lập và liên tục trong suốt thời hạn thuê, trừ trường hợp vi phạm pháp luật hoặc các quy định của hợp đồng này.',
              ),
              const _Bullet(
                'Hướng dẫn Bên B chấp hành đúng các quy định của địa phương, hoàn tất mọi thủ tục đăng ký tạm trú cho Bên B.',
              ),
              const Text(
                '* Trách nhiệm và nghĩa vụ của Bên Thuê:',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const _Bullet(
                'Chỉ sử dụng là nơi để ở, không sử dụng phòng làm nơi buôn bán, tàng trữ, chứa chấp những yếu tố vi phạm pháp luật.',
              ),
              const _Bullet(
                'Để đặt, tài sản, trang thiết bị trong nhà Bên B phải có trách nhiệm bảo quản cẩn thận không làm hư hỏng, mất mát thì Bên B chịu trách nhiệm thay mới.',
              ),
              const _Bullet(
                'Mọi việc sửa chữa, cải tạo, lắp đặt bổ sung các trang thiết bị làm ảnh hưởng đến kết cấu của căn phòng phải có sự đồng ý của Bên A thì Bên B mới thực hiện.',
              ),
              const SizedBox(height: 10),
              _ArticleTitle('Điều 5. Điều Khoản Chung'),
              const _Bullet(
                'Nếu đang trong thời hạn hợp đồng mà Bên B tự ý chấm dứt hợp đồng thì Bên B bị mất số tiền cọc. Ngược lại, nếu Bên A lấy lại phòng hoặc không cho Bên B thuê mặc dù chưa hết hạn hợp đồng thì Bên A trả gấp đôi tiền cọc cho Bên B.',
              ),
              const _Bullet(
                'Trường hợp có tranh chấp hoặc một bên vi phạm hợp đồng thì hai bên cùng nhau bàn bạc giải quyết, nếu không giải quyết được thì yêu cầu cơ quan có thẩm quyền giải quyết.',
              ),
              const _Bullet(
                'Hợp đồng này sẽ được thanh lý khi hết hạn thuê trong Điều 2.',
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          'BÊN CHO THUÊ',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const Text(
                          '(Ký và ghi rõ họ tên)',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 56),
                        Text(
                          detail.landlordName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        const Text(
                          'BÊN THUÊ',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const Text(
                          '(Ký và ghi rõ họ tên)',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 56),
                        Text(
                          detail.tenantName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _dash(String? value) {
    if (value == null || value.trim().isEmpty) {
      return '................................';
    }
    return value;
  }

  static String _money(num amount) =>
      '${amount.toStringAsFixed(0)} VND';

  static String _feeLine(RoomFee fee) {
    final method = fee.calculationMethod.toLowerCase();
    final amount = method == 'meter' ? fee.unitPrice : fee.baseAmount;
    final unit = switch (method) {
      'meter' => '/đơn vị đo',
      'per_person' => '/người/tháng',
      _ => '/thang',
    };
    return '${fee.feeTypeName}: ${_money(amount)}$unit.';
  }

  static int _monthsBetween(String start, String end) {
    final a = parseContractDate(start);
    final b = parseContractDate(end);
    if (a == null || b == null) return 0;
    final months = (b.year - a.year) * 12 + (b.month - a.month);
    return months < 0 ? 0 : months;
  }
}

class _ArticleTitle extends StatelessWidget {
  const _ArticleTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w800,
          height: 1.35,
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '$label: '),
            TextSpan(
              text: (value == null || value!.trim().isEmpty)
                  ? '................................'
                  : value!,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text('- $text'),
    );
  }
}
