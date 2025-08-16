````markdown
# 🚀 Flutter Google Sheets Database App

A powerful, open-source Flutter application that uses Google Sheets as a backend database via Google Apps Script as an API. Perfect for developers and startups looking for a lightweight, customizable database solution with a modern Arabic interface.

## ✨ Features

- 📱 **Responsive Arabic UI**: Clean and intuitive interface tailored for Arabic-speaking users.
- 🔄 **Real-Time Sync**: Seamlessly syncs data with Google Sheets.
- ⚡ **Full CRUD Operations**: Create, read, update, and delete user records.
- 📊 **Live Statistics**: Displays real-time counts of total, active, and inactive users.
- 🔒 **Input Validation**: Ensures robust data integrity with form validation.

## 🛠 Technologies Used

- **Flutter**: Cross-platform UI framework.
- **Dio**: HTTP client for API communication.
- **Riverpod with Hooks**: Reactive state management.
- **Google Sheets**: Backend database.
- **Google Apps Script**: Serverless API for data operations.

## 📋 Dependencies

The project uses the following Dart/Flutter packages:

| Package           | Version | Purpose                                      |
| ----------------- | ------- | -------------------------------------------- |
| `flutter`         | SDK     | Core framework for UI and app development    |
| `dio`             | ^5.7.0  | HTTP client for Google Apps Script API calls |
| `flutter_hooks`   | ^0.20.0 | Functional reactive programming with hooks   |
| `hooks_riverpod`  | ^2.5.0  | State management for reactive UI updates     |


To install, run:

```bash
flutter pub get
```
````

## 📋 Prerequisites

- **Flutter SDK**: Version 3.0.0 or higher.
- **Dart SDK**: Included with Flutter.
- **IDE**: Android Studio or Visual Studio Code.
- **Google Account**: Required for Google Sheets and Apps Script setup.

## 🚀 Installation and Setup

1. **Clone the Repository**

   ```bash
   git clone https://github.com/<your-username>/<your-repo>.git
   cd <your-repo>
   ```

2. **Install Dependencies**

   ```bash
   flutter pub get
   ```

3. **Set Up Google Apps Script**

   - Visit [Google Apps Script](https://script.google.com/).
   - Create a new project.
   - Copy the script code from the provided template at [google_script.js](google_script.js) or your own implementation (see [Google Apps Script docs](https://developers.google.com/apps-script)).
   - Save and deploy as a Web App:
     - Go to **Deploy > New Deployment**.
     - Select **Web app**.
     - Set **Execute as**: Me and **Who has access**: Anyone.
     - Copy the Web App URL.

   ## 📂 Google Apps Script File

   [google_script.js](/google_script.js)

4. **Configure the API URL**
   Create a file at `lib/core/config/config.dart`:

   ```dart
   /// Configuration for sensitive data.
   class Config {
     static const String googleScriptUrl = 'YOUR_GOOGLE_APPS_SCRIPT_URL_HERE';
   }
   ```

   **Important**: Add `lib/core/config/config.dart` to `.gitignore` to keep the URL private.

5. **Set Up Google Sheets**

   - Create a new Google Sheet.
   - Link it to your Google Apps Script project.
   - Ensure the sheet has these columns:
     - Created At
     - Name
     - Email
     - Phone
     - Status

6. **Run the Application**
   ```bash
   flutter run
   ```

## 🔧 Project Structure

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── config/
│   │   └── config.dart
│   ├── constants/
│   │   └── app_constants.dart
│   ├── services/
│   │   ├── http_client_interface.dart
│   │   ├── dio_http_client.dart
│   │   ├── api_response_handler.dart
│   │   └── service_providers.dart          
│   └── utils/
│       ├── validators.dart
│       └── user_statistics.dart
├── features/
│   ├── home/
│   │   ├── logic/
│   │   │   ├── models/
│   │   │   │   ├── user_model.dart
│   │   │   │   └── data_state.dart
│   │   │   ├── providers/
│   │   │   │   ├── data_notifier.dart
│   │   │   │   ├── data_notifier.dart
│   │   │   │   └── google_sheets_service_provider.dart
│   │   │   └── services/ 
│   │   │       └──  google_sheets_service.dart
│   │   ├── views/
│   │   │   ├── screens/
│   │   │   │   └── home_screen.dart
│   │   │   └── widgets/
│   │   │       ├── custom_app_bar.dart
│   │   │       ├── stats_cards.dart
│   │   │       ├── user_list_item.dart       
│   │   │       ├── user_form_dialog.dart
│   │   │       ├── empty_state_widget.dart
│   │   │       ├── loading_widget.dart       
│   │   │       └── custom_error_widget.dart
│   └── splash/
│       └── splash_screen.dart              
```

## 🔄 How It Works

- **Data Fetching**: Uses `dio` to send GET requests to Google Apps Script for user data.
- **Data Display**: Renders users in a list with real-time stats via `hooks_riverpod`.
- **CRUD Operations**: Sends POST requests to create, update, or delete users.
- **Synchronization**: Automatically updates Google Sheets on every operation.

## 💡 Usage Tips

- Ensure the Google Apps Script URL is valid and publicly accessible.
- Test with a stable internet connection.
- Use the debug console to troubleshoot API errors.
- Monitor Google Sheets to verify data updates.

## 🤝 Contributing

We welcome contributions from the community! To contribute:

- Fork the repository.
- Create a feature branch: `git checkout -b feature/your-feature-name`.
- Commit your changes: `git commit -m "Add your feature"`.
- Push to the branch: `git push origin feature/your-feature-name`.
- Open a Pull Request.

Please adhere to the [Code of Conduct](link-to-code-of-conduct) and follow the project’s coding style.

## 📄 License

This project is licensed under the MIT License.

## 📞 Support

For issues, questions, or feature requests, please open an issue on GitHub.

```

```
