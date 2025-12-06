//
//  AppDelegate.h
//  Safety Education
//
//  Created by Dominick Mason on 10/4/25.
//

#import <AppKit/AppKit.h>

@class NSTableView;
@class NSTextField;
@class NSPopUpButton;
@class NSTextView;

@interface AppDelegate : NSObject <NSApplicationDelegate, NSTableViewDataSource, NSTableViewDelegate>

@property (nonatomic, strong) NSWindow *window;
@property (nonatomic, strong) NSTextField *welcomeField;
@property (nonatomic, strong) NSTextField *welcomeLabel;

@property (nonatomic, strong) NSTextField *nameLabel;
@property (nonatomic, strong) NSTextField *nameField;
@property (nonatomic, strong) NSTextField *addressField;
@property (nonatomic, strong) NSTextField *addressLabel;

@property (nonatomic, strong) NSTextField *initialBalanceField;
@property (nonatomic, strong) NSTextField *balanceLabel;
@property (nonatomic, strong) NSTextField *paymentAmountField;
@property (nonatomic, strong) NSTextField *paymentsLabel;
@property (nonatomic, strong) NSTextField *selectedPaymentsLabel;
@property (nonatomic, strong) NSScrollView *paymentsScroll;

@property (nonatomic, strong) NSTextField *attendanceDateField;
@property (nonatomic, strong) NSTextField *attendanceNotesField;
@property (nonatomic, strong) NSTextField *attDateLabel;
@property (nonatomic, strong) NSTextField *attNotesLabel;
@property (nonatomic, strong) NSButton *addAttButton;
@property (nonatomic, strong) NSTextField *attLabel;
@property (nonatomic, strong) NSScrollView *attScroll;

@property (nonatomic, strong) NSTextField *programTypeLabel;
@property (nonatomic, strong) NSPopUpButton *attendanceStatusSelector;
@property (nonatomic, strong) NSPopUpButton *programTypeSelector;
@property (nonatomic, strong) NSTextView *attendanceView;

@property (nonatomic, strong) NSPopUpButton *clientSelector;
@property (nonatomic, strong) NSTableView *tableView;
@property (nonatomic, strong) NSScrollView *tableScroll;
@property (nonatomic, strong) NSTextView *paymentsView;

@property (nonatomic, strong) NSButton *viewClientDetailsButton;
@property (nonatomic, strong) NSButton *addPaymentButton;
@property (nonatomic, strong) NSButton *addClientButton;
@property (nonatomic, strong) NSButton *welcomeButton;
 


- (void)applicationDidFinishLaunching:(NSNotification *)aNotification;
- (void)applicationWillTerminate:(NSNotification *)aNotification;
- (void)addClient:(id)sender;
- (void)addPayment:(id)sender;
- (void)addAttendanceViewForRow: (NSInteger)row;
- (void)addAttendance: (id)sender;


 
@end
