import 'package:book/core/constant/app_color.dart';
import 'package:book/core/widget/premium_widgets.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ThemeShowcaseScreen extends StatefulWidget {
  static const String name = '/theme_showcase';

  const ThemeShowcaseScreen({Key? key}) : super(key: key);

  @override
  State<ThemeShowcaseScreen> createState() => _ThemeShowcaseScreenState();
}

class _ThemeShowcaseScreenState extends State<ThemeShowcaseScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = false;
  bool _obscurePassword = true;
  int _selectedStep = 0;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: Text('Premium Theme Showcase'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.cardBackground,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 24),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 700),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Color Palette Section
                _buildSection(context, 'Color Palette', [
                  _buildColorGrid(context),
                ]),

                SizedBox(height: 32),

                // Buttons Section
                _buildSection(context, 'Buttons', [
                  Column(
                    children: [
                      PrimaryButton(
                        label: 'Primary Button',
                        onPressed: () =>
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Primary button pressed!'),
                              ),
                            ),
                      ),
                      SizedBox(height: 12),
                      PrimaryButton(
                        label: 'Loading State',
                        isLoading: _isLoading,
                        onPressed: () {
                          setState(() => _isLoading = !_isLoading);
                          Future.delayed(Duration(seconds: 2), () {
                            if (mounted) {
                              setState(() => _isLoading = false);
                            }
                          });
                        },
                      ),
                      SizedBox(height: 12),
                      PrimaryButton(
                        label: 'With Icon',
                        icon: Icons.shopping_cart,
                        onPressed: () {},
                      ),
                      SizedBox(height: 12),
                      SecondaryButton(
                        label: 'Secondary Button',
                        icon: Icons.info,
                        onPressed: () {},
                      ),
                      SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: PrimaryButton(
                              label: 'Small',
                              width: 120,
                              onPressed: () {},
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: SecondaryButton(
                              label: 'Small',
                              width: 120,
                              onPressed: () {},
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ]),

                SizedBox(height: 32),

                // Cards Section
                _buildSection(context, 'Cards', [
                  PremiumCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Premium Card Example',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'This is a beautiful card component with proper shadow, padding, and border radius. Perfect for displaying content.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        SizedBox(height: 16),
                        PrimaryButton(label: 'Action', onPressed: () {}),
                      ],
                    ),
                  ),
                  SizedBox(height: 12),
                  PremiumCard(
                    backgroundColor: AppColors.successBackground,
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: AppColors.successGreen,
                          size: 32,
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Success Message',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Everything is working perfectly!',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ]),

                SizedBox(height: 32),

                // Input Fields Section
                _buildSection(context, 'Input Fields', [
                  PremiumTextField(
                    label: 'Email Address',
                    hintText: 'Enter your email',
                    prefixIcon: Icons.email,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  SizedBox(height: 20),
                  PremiumTextField(
                    label: 'Password',
                    hintText: 'Enter your password',
                    prefixIcon: Icons.lock,
                    obscureText: true,
                    suffixIcon: _obscurePassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                    onSuffixIconPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                  SizedBox(height: 20),
                  PremiumTextField(
                    label: 'Message',
                    hintText: 'Type your message',
                    maxLines: 4,
                  ),
                ]),

                SizedBox(height: 32),

                // Success Widget Section
                _buildSection(context, 'Success Animation', [
                  Center(
                    child: SuccessWidget(
                      title: 'Success!',
                      subtitle: 'Operation completed successfully',
                    ),
                  ),
                ]),

                SizedBox(height: 32),

                // Progress Steps Section
                _buildSection(context, 'Progress Steps', [
                  ProgressStepWidget(
                    steps: ['Order', 'Shipped', 'Delivered'],
                    currentStep: _selectedStep,
                  ),
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (int i = 0; i < 3; i++)
                        ElevatedButton(
                          onPressed: () => setState(() => _selectedStep = i),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _selectedStep == i
                                ? AppColors.primaryYellow
                                : AppColors.cardBackground,
                            foregroundColor: _selectedStep == i
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                          child: Text('Step ${i + 1}'),
                        ),
                    ],
                  ),
                ]),

                SizedBox(height: 32),

                // Typography Section
                _buildSection(context, 'Typography', [
                  _buildTypographyExample(
                    context,
                    'Display Large',
                    Theme.of(context).textTheme.displayLarge,
                  ),
                  _buildTypographyExample(
                    context,
                    'Headline Large',
                    Theme.of(context).textTheme.headlineLarge,
                  ),
                  _buildTypographyExample(
                    context,
                    'Title Large',
                    Theme.of(context).textTheme.titleLarge,
                  ),
                  _buildTypographyExample(
                    context,
                    'Body Large',
                    Theme.of(context).textTheme.bodyLarge,
                  ),
                  _buildTypographyExample(
                    context,
                    'Body Medium',
                    Theme.of(context).textTheme.bodyMedium,
                  ),
                  _buildTypographyExample(
                    context,
                    'Label Large',
                    Theme.of(context).textTheme.labelLarge,
                  ),
                ]),

                SizedBox(height: 40),

                // Navigation Button
                PrimaryButton(
                  label: 'View Order Confirmation Screen',
                  icon: Icons.check_circle,
                  onPressed: () => Get.toNamed('/order_confirmation'),
                ),

                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 16),
        PremiumCard(child: Column(children: [...children])),
      ],
    );
  }

  Widget _buildColorGrid(BuildContext context) {
    final colors = [
      ('Primary Yellow', AppColors.primaryYellow),
      ('Primary Yellow Dark', AppColors.primaryYellowDark),
      ('Primary Yellow Light', AppColors.primaryYellowLight),
      ('Background', AppColors.backgroundColor),
      ('Card Background', AppColors.cardBackground),
      ('Success Green', AppColors.successGreen),
      ('Error Red', AppColors.errorRed),
      ('Text Primary', AppColors.textPrimary),
      ('Text Secondary', AppColors.textSecondary),
      ('Text Light', AppColors.textLight),
      ('Teal Accent', AppColors.accentTeal),
      ('Border Color', AppColors.borderColor),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: colors.length,
      itemBuilder: (context, index) {
        final (name, color) = colors[index];
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderColor, width: 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(color: color.withOpacity(0.3), blurRadius: 8),
                  ],
                ),
              ),
              SizedBox(height: 8),
              Text(
                name,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTypographyExample(
    BuildContext context,
    String label,
    TextStyle? style,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.textLight,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'The quick brown fox jumps over the lazy dog',
            style: style?.copyWith(color: AppColors.textPrimary),
          ),
          PremiumDivider(),
        ],
      ),
    );
  }
}
