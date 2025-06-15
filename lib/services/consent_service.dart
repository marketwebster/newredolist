import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ConsentService {
  static final ConsentService _instance = ConsentService._internal();
  factory ConsentService() => _instance;
  ConsentService._internal();

  static const String _consentStatusKey = 'consent_status';
  bool _isConsentInitialized = false;

  Future<void> initialize() async {
    if (_isConsentInitialized) return;
    
    try {
      // Initialize MobileAds SDK
      await MobileAds.instance.initialize();
      
      // Request consent information update
      final params = ConsentRequestParameters(
        tagForUnderAgeOfConsent: false,
      );
      
      ConsentInformation.instance.requestConsentInfoUpdate(
        params,
        () async {
          // Consent info updated successfully
          if (await ConsentInformation.instance.isConsentFormAvailable() &&
              await ConsentInformation.instance.getConsentStatus() == ConsentStatus.required) {
            // Show consent form
            await loadAndShowConsentForm();
          }
        },
        (FormError error) {
          // Failed to update consent info
          debugPrint('Failed to update consent info: ${error.message}');
        },
      );
      
      _isConsentInitialized = true;
      
      // Save consent status for future reference
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _consentStatusKey, 
        (await ConsentInformation.instance.getConsentStatus()).toString(),
      );
      
    } catch (e) {
      debugPrint('Error initializing consent service: $e');
      rethrow;
    }
  }
  
  Future<void> loadAndShowConsentForm() async {
    try {
      ConsentForm.loadConsentForm(
        (ConsentForm? consentForm) async {
          if (consentForm == null) {
            debugPrint('Consent form is null');
            return;
          }
          
          final status = await ConsentInformation.instance.getConsentStatus();
          if (status == ConsentStatus.required) {
            consentForm.show((FormError? error) {
              if (error != null) {
                debugPrint('Error showing consent form: ${error.message}');
              }
            });
          }
        },
        (FormError error) {
          debugPrint('Error loading consent form: ${error.message}');
        },
      );
    } catch (e) {
      debugPrint('Error in loadAndShowConsentForm: $e');
    }
  }

  Future<void> requestConsent() async {
    try {
      await initialize();
      
      // Show the consent form
      await loadAndShowConsentForm();
      
      // Save updated consent status
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _consentStatusKey, 
        (await ConsentInformation.instance.getConsentStatus()).toString(),
      );
      
    } catch (e) {
      debugPrint('Error requesting consent: $e');
      rethrow;
    }
  }

  Future<void> showPrivacyOptionsForm() async {
    try {
      ConsentForm.showPrivacyOptionsForm(
        (FormError? error) {
          if (error != null) {
            debugPrint('Error showing privacy options: ${error.message}');
          }
        },
      );
    } catch (e) {
      debugPrint('Error showing privacy options form: $e');
      rethrow;
    }
  }

  Future<bool> isPersonalizedAdsAllowed() async {
    try {
      final status = await ConsentInformation.instance.getConsentStatus();
      return status == ConsentStatus.obtained;
    } catch (e) {
      debugPrint('Error checking personalized ads permission: $e');
      return false;
    }
  }
  
  Future<bool> canShowAds() async {
    try {
      final status = await ConsentInformation.instance.getConsentStatus();
      return status != ConsentStatus.unknown;
    } catch (e) {
      debugPrint('Error checking if can show ads: $e');
      return false;
    }
  }
}
