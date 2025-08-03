package com.example.new_chatbot

import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class ChatbotHandler(private val context: Context) {
    companion object {
        private const val CHANNEL_NAME = "com.example.chatbot/channel"
        
        // Chatbot options
        private const val OPTION_REGISTER = "register_visitor"
        private const val OPTION_GRIEVANCE = "add_grievance"
        private const val OPTION_MAP = "google_map"
        private const val OPTION_EPASS = "get_e_pass"
        private const val OPTION_EXIT = "exit"

        fun setup(flutterEngine: FlutterEngine, context: Context) {
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL_NAME).setMethodCallHandler(
                ChatbotMethodCallHandler(context)
            )
        }
    }

    private class ChatbotMethodCallHandler(private val context: Context) : MethodCallHandler {
        override fun onMethodCall(call: MethodCall, result: Result) {
            when (call.method) {
                "initializeChatbot" -> handleInitialize(result)
                "processMessage" -> handleProcessMessage(call, result)
                else -> result.notImplemented()
            }
        }

        private fun handleInitialize(result: Result) {
            val welcomeMessage = """
                Welcome to our service! Please choose an option:
                1. Register a Visitor
                2. Add Grievance
                3. Google Map
                4. Get E-Pass
                5. Exit
            """.trimIndent()
            result.success(welcomeMessage)
        }

        private fun handleProcessMessage(call: MethodCall, result: Result) {
            val message = call.argument<String>("message")?.trim() ?: ""
            val response = processUserInput(message)
            result.success(response)
        }

        private fun processUserInput(input: String): String {
            return when {
                input.equals("1", ignoreCase = true) || 
                input.contains("register", ignoreCase = true) -> {
                    "OPTION_SELECTED:$OPTION_REGISTER|Please provide visitor details"
                }
                input.equals("2", ignoreCase = true) || 
                input.contains("grievance", ignoreCase = true) -> {
                    "OPTION_SELECTED:$OPTION_GRIEVANCE|Please describe your grievance"
                }
                input.equals("3", ignoreCase = true) || 
                input.contains("map", ignoreCase = true) -> {
                    "OPTION_SELECTED:$OPTION_MAP|Opening map services"
                }
                input.equals("4", ignoreCase = true) || 
                input.contains("pass", ignoreCase = true) -> {
                    "OPTION_SELECTED:$OPTION_EPASS|Please provide your details for E-Pass"
                }
                input.equals("5", ignoreCase = true) || 
                input.contains("exit", ignoreCase = true) -> {
                    "OPTION_SELECTED:$OPTION_EXIT|Thank you for using our services"
                }
                else -> {
                    "Sorry, I didn't understand. Please choose an option (1-5):\n" +
                    "1. Register Visitor\n2. Add Grievance\n" +
                    "3. Google Map\n4. Get E-Pass\n5. Exit"
                }
            }
        }
    }
}