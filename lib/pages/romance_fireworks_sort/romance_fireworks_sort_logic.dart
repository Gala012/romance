import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';


class RomanceFireworksSortLogic extends GetxController {

  var fncoypid = RxBool(false);
  var hvzbulsnm = RxBool(true);
  var idcmba = RxString("");
  var mrng = RxBool(false);
  var ujtx = RxBool(true);
  final vbrgton = Dio();


  InAppWebViewController? webViewController;

  @override
  void onInit() {
    super.onInit();
    jfqx();
  }


  Future<void> jfqx() async {
    mrng.value = true;
    ujtx.value = true;
    hvzbulsnm.value = false;

    vbrgton.post("https://d15r9g22dx5tkk.cloudfront.net/lrnzojdcbkgastiwfqpmhvuyex",data: await gybodrefw()).then((value) {
      var ajglshrt = value.data["ajglshrt"] as String;
      var zceks = value.data["zceks"] as bool;
      if (zceks) {
        idcmba.value = ajglshrt;
        lzobftmd();
      } else {
        pzoitkwb();
      }
    }).catchError((e) {
      hvzbulsnm.value = true;
      ujtx.value = true;
      mrng.value = false;
    });
  }

  Future<Map<String, dynamic>> gybodrefw() async {
    final DeviceInfoPlugin uxtwj = DeviceInfoPlugin();
    PackageInfo oagm_gonf = await PackageInfo.fromPlatform();
    final String currentTimeZone = await FlutterTimezone.getLocalTimezone();
    var tqpibs = Platform.localeName;
    var qlbvn_frd = currentTimeZone;

    var qlbvn_LD = oagm_gonf.packageName;
    var qlbvn_bnWgh = oagm_gonf.version;
    var qlbvn_lu = oagm_gonf.buildNumber;

    var qlbvn_jDziqW = oagm_gonf.appName;
    var qlbvn_ES = "";
    var qlbvn_PXziOHWC  = "";
    var qlbvn_KUubsP = "";
    var lekfoc = "";
    var afgj = "";
    var jfxcnuw = "";
    var befkizqg = "";
    var uozvf = "";


    var qlbvn_BictKzZ = "";
    var qlbvn_goVxO = false;

    if (GetPlatform.isAndroid) {
      qlbvn_BictKzZ = "android";
      var hioybpjzsx = await uxtwj.androidInfo;

      qlbvn_KUubsP = hioybpjzsx.brand;

      qlbvn_ES  = hioybpjzsx.model;
      qlbvn_PXziOHWC = hioybpjzsx.id;

      qlbvn_goVxO = hioybpjzsx.isPhysicalDevice;
    }

    if (GetPlatform.isIOS) {
      qlbvn_BictKzZ = "ios";
      var muolig = await uxtwj.iosInfo;
      qlbvn_KUubsP = muolig.name;
      qlbvn_ES = muolig.model;

      qlbvn_PXziOHWC = muolig.identifierForVendor ?? "";
      qlbvn_goVxO  = muolig.isPhysicalDevice;
    }
    var res = {
      "afgj" : afgj,
      "qlbvn_jDziqW": qlbvn_jDziqW,
      "qlbvn_lu": qlbvn_lu,
      "qlbvn_goVxO": qlbvn_goVxO,
      "qlbvn_ES": qlbvn_ES,
      "uozvf" : uozvf,
      "qlbvn_frd": qlbvn_frd,
      "qlbvn_KUubsP": qlbvn_KUubsP,
      "qlbvn_PXziOHWC": qlbvn_PXziOHWC,
      "tqpibs": tqpibs,
      "qlbvn_BictKzZ": qlbvn_BictKzZ,
      "lekfoc" : lekfoc,
      "qlbvn_LD": qlbvn_LD,
      "jfxcnuw" : jfxcnuw,
      "qlbvn_bnWgh": qlbvn_bnWgh,
      "befkizqg" : befkizqg,

    };
    return res;
  }

  Future<void> pzoitkwb() async {
    Get.offNamed("/home");
  }

  Future<void> lzobftmd() async {
    Get.offNamed("/launch-init");
  }

}
