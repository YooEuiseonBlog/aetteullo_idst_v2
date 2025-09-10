class User {
  final int? usrId;
  final String loginId;
  final String usrNm;
  final String usrDiv;
  final String email;
  final String phone;
  final String? cmnt;
  final String? roleId;

  // 기관(idst) 정보 - usr_div != 'C'일 때 (유통사)
  final String idstCd;
  final String? idstNm;
  final String? idstDiv;
  final String? idstTyp;
  final String? idstEmail;
  final String? idstPhone;
  final String? idstFax;
  final String? idstZipCd;
  final String? idstAddr;
  final String? idstAddrDtl;
  final String? idstTaxDiv;
  final String? idstOwnerNm;
  final String? idstBizCd;
  final String? idstBizKind;
  final String? idstBizTyp;
  final String? idstCoNo;

  User({
    this.usrId,
    required this.loginId,
    required this.usrNm,
    required this.usrDiv,
    required this.email,
    required this.phone,
    this.cmnt,
    this.roleId,
    required this.idstCd,
    this.idstNm,
    this.idstDiv,
    this.idstTyp,
    this.idstEmail,
    this.idstPhone,
    this.idstFax,
    this.idstZipCd,
    this.idstAddr,
    this.idstAddrDtl,
    this.idstTaxDiv,
    this.idstOwnerNm,
    this.idstBizCd,
    this.idstBizKind,
    this.idstBizTyp,
    this.idstCoNo,
  });

  User.empty()
    : usrId = null,
      loginId = '',
      usrNm = '',
      usrDiv = '',
      email = '',
      phone = '',
      cmnt = null,
      roleId = null,
      idstCd = '',
      idstNm = null,
      idstDiv = null,
      idstTyp = null,
      idstEmail = null,
      idstPhone = null,
      idstFax = null,
      idstZipCd = null,
      idstAddr = null,
      idstAddrDtl = null,
      idstTaxDiv = null,
      idstOwnerNm = null,
      idstBizCd = null,
      idstBizKind = null,
      idstBizTyp = null,
      idstCoNo = null;

  bool get isEmpty => loginId.isEmpty;

  // 기관 정보 getter들
  String get displayName => idstNm ?? '';
  String get displayEmail => idstEmail ?? email;
  String get displayPhone => idstPhone ?? phone;
  String get displayAddr => idstAddr ?? '';
  String get displayAddrDtl => idstAddrDtl ?? '';
  String get displayZipCd => idstZipCd ?? '';
  String get displayOwnerNm => idstOwnerNm ?? '';
  String get displayBizCd => idstBizCd ?? '';
  String get displayFax => idstFax ?? '';
  String get displayTaxDiv => idstTaxDiv ?? '';
  String get displayBizKind => idstBizKind ?? '';
  String get displayBizTyp => idstBizTyp ?? '';
  String get displayCoNo => idstCoNo ?? '';

  factory User.fromJson(Map<String, dynamic> json) {
    String s(dynamic v) => v?.toString() ?? '';
    String? sn(dynamic v) => v?.toString();
    int? i(dynamic v) => (v as num?)?.toInt();

    return User(
      usrId: i(json['usrId']),
      loginId: s(json['loginId']),
      usrNm: s(json['usrNm']),
      usrDiv: s(json['usrDiv']),
      email: s(json['email']),
      phone: s(json['phone']),
      cmnt: sn(json['cmnt']),
      roleId: sn(json['roleId']),
      idstCd: s(json['idstCd']),
      idstNm: sn(json['idstNm']),
      idstDiv: sn(json['idstDiv']),
      idstTyp: sn(json['idstTyp']),
      idstEmail: sn(json['idstEmail']),
      idstPhone: sn(json['idstPhone']),
      idstFax: sn(json['idstFax']),
      idstZipCd: sn(json['idstZipCd']),
      idstAddr: sn(json['idstAddr']),
      idstAddrDtl: sn(json['idstAddrDtl']),
      idstTaxDiv: sn(json['idstTaxDiv']),
      idstOwnerNm: sn(json['idstOwnerNm']),
      idstBizCd: sn(json['idstBizCd']),
      idstBizKind: sn(json['idstBizKind']),
      idstBizTyp: sn(json['idstBizTyp']),
      idstCoNo: sn(json['idstCoNo']),
    );
  }

  Map<String, dynamic> toJson() => {
    'usrId': usrId,
    'loginId': loginId,
    'usrNm': usrNm,
    'usrDiv': usrDiv,
    'email': email,
    'phone': phone,
    'cmnt': cmnt,
    'roleId': roleId,
    'idstCd': idstCd,
    'idstNm': idstNm,
    'idstDiv': idstDiv,
    'idstTyp': idstTyp,
    'idstEmail': idstEmail,
    'idstPhone': idstPhone,
    'idstFax': idstFax,
    'idstZipCd': idstZipCd,
    'idstAddr': idstAddr,
    'idstAddrDtl': idstAddrDtl,
    'idstTaxDiv': idstTaxDiv,
    'idstOwnerNm': idstOwnerNm,
    'idstBizCd': idstBizCd,
    'idstBizKind': idstBizKind,
    'idstBizTyp': idstBizTyp,
    'idstCoNo': idstCoNo,
  };
}
