import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:learning_cyber_security/utils/app_constants.dart';
import 'package:learning_cyber_security/view_model/coin_managment.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

// Keep your existing imports
import 'package:learning_cyber_security/ads/AdsVariable.dart';
import 'package:learning_cyber_security/ads/ads_loading_util.dart';
import 'package:learning_cyber_security/utils/custome_buttom.dart';
import 'package:learning_cyber_security/view/premium_screen.dart';
import 'package:learning_cyber_security/utils/app_colors.dart';
import 'package:learning_cyber_security/utils/custom_appbar.dart';
import 'package:learning_cyber_security/utils/custom_text.dart';
import 'package:learning_cyber_security/utils/navigation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../ads/ads_init_utils.dart';
import '../ads/analytics_service.dart';
import '../l10n/app_localizations.dart';
import '../utils/globalVariables.dart';
import '../view_model/ai_chat_provider.dart';

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int currentCoins = 0;


  @override
  void initState() {
    // TODO: implement initState
    _fetchCoins();
    FirebaseAnalyticsService.logEvent(eventName: "CS_AI_CHAT_SCREEN");
    super.initState();
  }

  Future<void> _fetchCoins() async {
    final prefs =
    await SharedPreferences.getInstance();
    prefs.setBool('isFirstLaunch', false);

    String deviceId = await context.read<CoinProvider>().getRandomId();

    // Fetch updated coins from Provider
    await context.read<CoinProvider>().fetchCoins();

    // Now read the updated value
    setState(() {
      currentCoins = context.read<CoinProvider>().coins;
      print("Correct coin is $currentCoins"); // Now it will match!
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    // Slight delay to ensure the list has rendered the new item
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }



  void _handleSendMessage() {
    FocusScope.of(context).unfocus();
    final text = _controller.text.trim();

    if (text.isEmpty) {
      _showToast("Please ask something");
      return;
    }
    showLog("this is coins ${context.read<CoinProvider>().coins}");
    showLog("this is free coins ${AdsVariable.cs_reduce_coin_on_apicall}");

    if(context.read<CoinProvider>().coins >= AdsVariable.cs_reduce_coin_on_apicall){
      showLog("this is coins ${context.read<CoinProvider>().coins}");
      _controller.clear();
      context.read<AIChatProvider>().sendMessage(text, context);
      _scrollToBottom();
    }
    else{
      showLog("this is premium call");
      if(GlobalVariables.isPremiumUser){
        showLog("this is premium user ");
        _controller.clear();
        context.read<AIChatProvider>().sendMessage(text, context);
        _scrollToBottom();
      }
      else{
        showLog("this is premium rewared ads call");
        _showPremiumOrAdDialog(
          onAdSuccess: () {
            _controller.clear();
            context.read<AIChatProvider>().sendMessage(text, context);
            _scrollToBottom();
          },
        );
      }
    }
  }

  void _showToast(String msg) {
    Fluttertoast.showToast(
      msg: msg,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: AppColors.backgroundColor.withOpacity(0.5),
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  Future<void> _showPremiumOrAdDialog({required VoidCallback onAdSuccess}) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _PremiumGateDialog(
        outerContext: context,
        onAdWatched: onAdSuccess,
      ),
    );
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 50.w),
            child: Column(
              children: [
                // Chat Area
                Expanded(
                  child: Consumer<AIChatProvider>(
                    builder: (context, provider, child) {
                      if (provider.messages.isEmpty) return const _EmptyStateWidget();

                      return ListView.builder(
                        controller: _scrollController,
                        padding: EdgeInsets.only(top: 220.h, bottom: 20.h),
                        itemCount: provider.messages.length,
                        itemBuilder: (context, index) {
                          final msg = provider.messages[index];
                          return _MessageBubble(message: msg.text, isUser: msg.isUser);
                        },
                      );
                    },
                  ),
                ),

                // Loader
                Consumer<AIChatProvider>(
                  builder: (context, provider, child) {
                    return provider.isLoading
                        ? const _LoadingIndicatorWidget()
                        : const SizedBox.shrink();
                  },
                ),

                // Input
                _InputArea(
                  controller: _controller,
                  onSendPressed: _handleSendMessage,
                ),
              ],
            ),
          ),

          // AppBar
          Positioned(
            top: 0, left: 0, right: 0,
            child: CustomAppbar(
              name: AppLocalizations.of(context)?.cyberAIAssistant ?? 'Cyber AI Assistant',
              onTap: () => AdsSplashUtils.onShowAds(context, () {
                AppNavigation.NavigationBack(context);
              }),
            ),
          ),
        ],
      ),
    );
  }
}
 
class _PremiumGateDialog extends StatelessWidget {
  final BuildContext outerContext;
  final VoidCallback onAdWatched;

  const _PremiumGateDialog({
    required this.outerContext,
    required this.onAdWatched,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        width: 900.w,
        padding: EdgeInsets.fromLTRB(40.h, 30.h, 40.h, 40.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.black.withOpacity(0.95), Colors.black.withOpacity(0.85)],
          ),
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(width: 1, color: Colors.white.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Close Button
            Align(
              alignment: Alignment.centerRight,
              child: CustomeButtomWithImageFit(
                height: 65.h, width: 80.w,
                isShowAd: false,
                image: "assets/premium/cancle.png",
                onTap: () => Navigator.pop(context),
                child: const SizedBox(),
              ),
            ),

            CustomText(
              text: AppLocalizations.of(outerContext)?.howdidyouliketogeneratelyrice ?? 'How would you like to continue?',
              fontSize: 40,
              textColor: AppColors.secondaryText,
              fontFamily: 'sregular',
              width: 800,
              maxline: 3,
              align: TextAlign.center,
            ),
            SizedBox(height: 40.h),

            Row(
              children: [
                // Upgrade Button
                Expanded(
                  child: CustomeButtomTrasperant(
                    height: 95.h,
                    width: 350.w,
                    onTap: () {
                      Navigator.pop(context);
                      AppNavigation.NavigationPush(
                          outerContext,
                          PremiumScreen(
                              isFromSplash: false,
                              onDone: () {
                                onAdWatched();
                              }
                          ),
                      );
                    },
                    child: Center(
                      child: CustomText(
                        text: AppLocalizations.of(outerContext)?.upgradeTo ?? 'Upgrade to premium',
                        fontSize: 36,
                        textColor: AppColors.primaryText,
                        fontFamily: 'sregular',
                        width: 300,
                        maxline: 1,
                        align: TextAlign.center,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 20.w),

                // Watch Ad Button
                Expanded(
                  child: CustomeButtomWithImageFit(
                    height: 95.h,
                    width: 350.w,
                    image: "assets/intro/button.png",
                    isShowAd: false,
                    onTap: () {
                      Navigator.pop(context);
                      AdsLoadUtil.loadAndShowRewardedAdOnce(
                        context: outerContext,
                        adId: AdsVariable.cs_rewardedAd,
                        onDismissed: onAdWatched,
                      );
                    },
                    child: Center(
                      child: CustomText(
                        text: AppLocalizations.of(outerContext)?.showad ?? 'Watch Ad',
                        fontSize: 40,
                        textColor: Colors.white,
                        fontFamily: 'sregular',
                        width: 300,
                        maxline: 1,
                        align: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InputArea extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSendPressed;

  const _InputArea({required this.controller, required this.onSendPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 25.h),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.white.withOpacity(0.1), Colors.white.withOpacity(0.03)],
                ),
                borderRadius: BorderRadius.circular(24.r),
                border: Border.all(color: Colors.white.withOpacity(0.15)),
              ),
              child: TextField(
                controller: controller,
                maxLines: null,
                maxLength: 200,
                onTapOutside: (event) {
                  FocusScope.of(context).unfocus();
                },
                autocorrect: true,
                cursorColor: AppColors.primaryText,
                textInputAction: TextInputAction.send,
                style: TextStyle(color: AppColors.primaryText, fontSize: 38.sp, fontFamily: 'sregular'),
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context)?.askaaboutcyber ?? 'Ask about cybersecurity...',
                  hintStyle: TextStyle(color: AppColors.secondaryText, fontSize: 40.sp, fontFamily: 'sregular'),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 25.h),
                ),
                onSubmitted: (_) => onSendPressed(),
              ),
            ),
          ),
          SizedBox(width: 20.w),
          CustomeButtomTrasperant(
            width: 150.w, height: 150.w,
            padding: EdgeInsets.all(25.w),
            onTap: onSendPressed,
            child: Image.asset("assets/ai_chat/send.png", height: 30.h),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final String message;
  final bool isUser;

  const _MessageBubble({required this.message, required this.isUser});

  @override
  Widget build(BuildContext context) {
    final userColors = [Colors.blue.withOpacity(0.2), Colors.blue.withOpacity(0.1)];
    final botColors = [Colors.white.withOpacity(0.15), Colors.white.withOpacity(0.05)];

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.fromLTRB(
            isUser ? 100.w : 0, 0, isUser ? 0 : 100.w, 20.h
        ),
        padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 25.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: isUser ? userColors : botColors),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24.r),
            topRight: Radius.circular(24.r),
            bottomLeft: Radius.circular(isUser ? 24.r : 4.r),
            bottomRight: Radius.circular(isUser ? 4.r : 24.r),
          ),
          border: Border.all(
            color: isUser ? Colors.blue.withOpacity(0.2) : Colors.white.withOpacity(0.15),
          ),
        ),
        child: CustomText(
          text: message,
          fontSize: 38,
          textColor: AppColors.primaryText,
          fontFamily: 'sregular',
          width: 850,
          maxline: 200,
          align: TextAlign.start,
        ),
      ),
    );
  }
}

class _LoadingIndicatorWidget extends StatelessWidget {
  const _LoadingIndicatorWidget();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 20.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(width: 20, height: 20,
            child:  Lottie.asset(
            "assets/home/lodder2.json",
            height: 200.h,
          ),),
          SizedBox(width: 15.w),
          CustomText(
            text: AppLocalizations.of(context)?.aiisthinking ??  'AI is thinking...',
            fontSize: 35,
            textColor: AppColors.secondaryText,
            fontFamily: 'sregular',
            width: 300,
            maxline: 1,
          ),
        ],
      ),
    );
  }
}

class _EmptyStateWidget extends StatelessWidget {
  const _EmptyStateWidget();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomText(
            text: AppLocalizations.of(context)?.startaconversation ??'Start a Conversation',
            fontSize: 50,
            textColor: AppColors.primaryText,
            fontFamily: 'obold',
            width: 600,
            maxline: 2,
            align: TextAlign.center,
          ),
          SizedBox(height: 15.h),
          CustomText(
            text: AppLocalizations.of(context)?. askmeanything ??'Ask me anything about cybersecurity!',
            fontSize: 38,
            textColor: AppColors.secondaryText,
            fontFamily: 'sregular',
            width: 800,
            maxline: 2,
            align: TextAlign.center,
          ),
          SizedBox(height: 15.h),
          CustomText(
            text: '${AppLocalizations.of(context)?.youhave ?? "You have"} ${context.read<CoinProvider>().coins} ${AppLocalizations.of(context)?.freechat ?? "Free Chat"}',
            fontSize: 38,
            textColor: AppColors.secondaryText,
            fontFamily: 'sregular',
            width: 800,
            maxline: 2,
            align: TextAlign.center,
          ),
        ],
      ),
    );
  }
}