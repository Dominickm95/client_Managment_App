//
//  AppDelegate.m
//  Safety Education
//
//  Created by Dominick Mason on 10/4/25.
// Objective-C++ implementation for the GUI, integrating with C++ Client

#import "AppDelegate.h"
#import "appState.h"
#include "Client.h"  // C++ header
#include <Foundation/Foundation.h>

@implementation AppDelegate

-(void)updateViewLayout {
    
    //Gets State from C++ view model
    
    ClientViewState viewState = getViewState();
    
    NSArray *welcomeElements = @[
        //self.welcomeField,
        self.welcomeLabel,
        self.welcomeButton
    ];
    
    NSArray *clientCreationElements = @[
        self.nameField,
        self.nameLabel,
        self.addressLabel,
        self.addressField,
        self.balanceLabel,
        self.initialBalanceField,
        self.programTypeLabel,
        self.programTypeSelector,
        self.selectedPaymentsLabel,
        self.paymentsLabel,        // Payment Amt: label
        self.paymentAmountField,   // Payment Amt: field
        self.clientSelector,       // Client Selector (needed to switch context)
        self.addPaymentButton,
        self.clientSelector,
        self.addClientButton
    ];
    
    NSArray *clientManageElements = @[
        
        self.viewClientDetailsButton
    ];
    
    NSArray *transactionElements = @[
    
        self.attendanceDateField,
        self.attendanceNotesField,
        self.attendanceStatusSelector,
        self.addPaymentButton,
        self.attDateLabel,
        self.attNotesLabel,
        self.addAttButton
        
    ];
    
    NSArray *outputElements = @[
        self.tableView,
        self.tableScroll,
        self.attendanceView,
        self.paymentsScroll,
        self.paymentsView,
        self.attLabel,
        self.attScroll
    ];
    
    switch (viewState) {
        case ClientViewState::welcome: {
            for (NSView *element in welcomeElements) {
                [element setHidden:NO];
            }
            
            for (NSView *element in clientCreationElements) {
                [element setHidden:YES];
            }
            
            for (NSView *element in clientManageElements) {
                [element setHidden:YES];
            }
            
            for (NSView *element in transactionElements) {
                [element setHidden:YES];
            }

            for (NSView *element in outputElements) {
                [element setHidden:YES];
            }

            break;
        }
        
        case ClientViewState::ClientManagementMainView: {
            for (NSView *element in welcomeElements) {
                [element setHidden:YES];
            }
            
            for (NSView *element in clientCreationElements) {
                [element setHidden:NO];
            }
            
            for (NSView *element in clientManageElements) {
                [element setHidden:NO];
            }
            
            for (NSView *element in transactionElements) {
                [element setHidden:YES];
            }

            for (NSView *element in outputElements) {
                if (element == self.tableScroll || element == self.tableView){
                    [element setHidden:NO];
                } else {
                    [element setHidden:YES];

                }
            }

            break;
        }
        case ClientViewState::ClientDetails: {
            for (NSView *element in welcomeElements) {
                [element setHidden:YES];
            }
            
            for (NSView *element in clientCreationElements) {
                [element setHidden:YES];
            }
            
            [self.tableScroll setHidden:YES];
            
            for (NSView *element in clientManageElements) {
                [element setHidden:NO];
            }
            
            
            for (NSView *element in transactionElements) {
                [element setHidden:YES];
            }

            for (NSView *element in outputElements) {
                if (element == self.tableScroll){
                    [element setHidden:YES];
                } else {
                    [element setHidden:NO];

                }
            }

            break;
        }
    }
}

- (void)applicationDidFinishLaunching:(NSNotification *)aNotification {
    // Create main window
    NSRect frame = NSMakeRect(0, 0, 600, 500);
    self.window = [[NSWindow alloc] initWithContentRect:frame
                                              styleMask:(NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable)
                                                backing:NSBackingStoreBuffered
                                                  defer:NO];
    [self.window center];
    [self.window setTitle:@"Client Manager"];
    
    //Welcome Label
    self.welcomeLabel = [[NSTextField alloc] initWithFrame:NSMakeRect(205, 260, 240, 24)];
    [self.welcomeLabel setStringValue:@"Welcome To Safety Education"];
    [self.welcomeLabel setBezeled:NO];
    [self.welcomeLabel setDrawsBackground:NO];
    [self.welcomeLabel setEditable:NO];
    [[self.window contentView] addSubview:self.welcomeLabel];
    //self.welcomeField = [[NSTextField alloc] initWithFrame:NSMakeRect(200, 230, 200, 24)];
    
    [[self.window contentView] addSubview:self.welcomeField];
    // Welcome button
    self.welcomeButton = [[NSButton alloc] initWithFrame:NSMakeRect(250, 200, 100, 24)];
    [self.welcomeButton setTitle:@"Enter"];
    [self.welcomeButton setTarget:self];
    [self.welcomeButton setAction:@selector(enterAppMain:)];
    [[self.window contentView] addSubview:self.welcomeButton];
    
    
    // Name label and field
    self.nameLabel = [[NSTextField alloc] initWithFrame:NSMakeRect(20, 450, 100, 24)];
    [self.nameLabel setStringValue:@"Name:"];
    [self.nameLabel setBezeled:NO];
    [self.nameLabel setDrawsBackground:NO];
    [self.nameLabel setEditable:NO];
    [[self.window contentView] addSubview:self.nameLabel];
    
    self.nameField = [[NSTextField alloc] initWithFrame:NSMakeRect(130, 450, 200, 24)];
    [[self.window contentView] addSubview:self.nameField];
   
    

    // Address label and field
    self.addressLabel = [[NSTextField alloc] initWithFrame:NSMakeRect(20, 420, 100, 24)];
    [self.addressLabel setStringValue:@"Address:"];
    [self.addressLabel setBezeled:NO];
    [self.addressLabel setDrawsBackground:NO];
    [self.addressLabel setEditable:NO];
    [[self.window contentView] addSubview:self.addressLabel];
    self.addressField = [[NSTextField alloc] initWithFrame:NSMakeRect(130, 420, 200, 24)];
    [[self.window contentView] addSubview:self.addressField];
    
    // Add Client button
    self.addClientButton = [[NSButton alloc] initWithFrame:NSMakeRect(340, 450, 100, 24)];
    [self.addClientButton setTitle:@"Add Client"];
    [self.addClientButton setTarget:self];
    [self.addClientButton setAction:@selector(addClient:)];
    [[self.window contentView] addSubview:self.addClientButton];


    // Initial Balance label and field
    self.balanceLabel = [[NSTextField alloc] initWithFrame:NSMakeRect(20, 390, 100, 24)];
    [self.balanceLabel setStringValue:@"Init Balance:"];
    [self.balanceLabel setBezeled:NO];
    [self.balanceLabel setDrawsBackground:NO];
    [self.balanceLabel setEditable:NO];
    [[self.window contentView] addSubview:self.balanceLabel];
    self.initialBalanceField = [[NSTextField alloc] initWithFrame:NSMakeRect(130, 390, 200, 24)];
    [[self.window contentView] addSubview:self.initialBalanceField];
    
    //Program Type label and field
    self.programTypeLabel = [[NSTextField alloc] initWithFrame:NSMakeRect(20, 360, 100, 24)];
    [self.programTypeLabel setStringValue:@"Program Type:"];
    [self.programTypeLabel setBezeled:NO];
    [self.programTypeLabel setDrawsBackground:NO];
    [self.programTypeLabel setEditable:NO];
    [[self.window contentView] addSubview:self.programTypeLabel];
    
    self.programTypeSelector = [[NSPopUpButton alloc] initWithFrame:NSMakeRect(130, 360, 100, 24) pullsDown:NO];
    [self.programTypeSelector addItemsWithTitles:@[@"3 Month", @"Six Month", @"1 Year"]];
    [[self.window contentView] addSubview:self.programTypeSelector];

  
    // Payment Amount label and field
    self.paymentsLabel = [[NSTextField alloc] initWithFrame:NSMakeRect(20, 330, 100, 24)];
    [self.paymentsLabel setStringValue:@"Payment Amt:"];
    [self.paymentsLabel setBezeled:NO];
    [self.paymentsLabel setDrawsBackground:NO];
    [self.paymentsLabel setEditable:NO];
    [[self.window contentView] addSubview:self.paymentsLabel];
    self.paymentAmountField = [[NSTextField alloc] initWithFrame:NSMakeRect(130, 330, 200, 24)];
    [[self.window contentView] addSubview:self.paymentAmountField];

    // Client selector for payments
    self.clientSelector = [[NSPopUpButton alloc] initWithFrame:NSMakeRect(340, 330, 200, 24)];
    [[self.window contentView] addSubview:self.clientSelector];

    // Add Payment button
    self.addPaymentButton = [[NSButton alloc] initWithFrame:NSMakeRect(335, 300, 130, 24)];
    [self.addPaymentButton setTitle:@"Add Payment"];
    [self.addPaymentButton setTarget:self];
    [self.addPaymentButton setAction:@selector(addPayment:)];
    [[self.window contentView] addSubview:self.addPaymentButton];
    
    self.viewClientDetailsButton = [[NSButton alloc] initWithFrame:NSMakeRect(470, 300, 130, 24)];
    [self.viewClientDetailsButton setTitle:@"Manage Client"];
    [self.viewClientDetailsButton setTarget:self];
    [self.viewClientDetailsButton setAction:@selector(ViewClientDetails:)];
    [[self.window contentView] addSubview:self.viewClientDetailsButton];

    // Payments display label
    self.selectedPaymentsLabel = [[NSTextField alloc] initWithFrame:NSMakeRect(20, 300, 200, 24)];
    [self.selectedPaymentsLabel setStringValue:@"Selected Client Payments:"];
    [self.selectedPaymentsLabel setBezeled:NO];
    [self.selectedPaymentsLabel setDrawsBackground:NO];
    [self.selectedPaymentsLabel setEditable:NO];
    [[self.window contentView] addSubview:self.selectedPaymentsLabel];

    // Payments text view
    self.paymentsScroll = [[NSScrollView alloc] initWithFrame:NSMakeRect(20, 220, 560, 70)];
    self.paymentsView = [[NSTextView alloc] initWithFrame:NSMakeRect(0, 0, 560, 70)];
    [self.paymentsView setEditable:NO];
    [self.paymentsScroll setDocumentView:self.paymentsView];
    [[self.window contentView] addSubview:self.paymentsScroll];

    // Attendance UI (New: Below payments)

    self.attDateLabel = [[NSTextField alloc] initWithFrame:NSMakeRect(20, 180, 100, 24)];
    [self.attDateLabel setStringValue:@"Att. Date:"];
    [self.attDateLabel setBezeled:NO]; [self.attDateLabel setDrawsBackground:NO]; [self.attDateLabel setEditable:NO];
    [[self.window contentView] addSubview:self.attDateLabel];
    self.attendanceDateField = [[NSTextField alloc] initWithFrame:NSMakeRect(130, 180, 200, 24)];
    [[self.window contentView] addSubview:self.attendanceDateField];

    self.attendanceStatusSelector = [[NSPopUpButton alloc] initWithFrame:NSMakeRect(340, 180, 200, 24)];
    [self.attendanceStatusSelector addItemsWithTitles:@[@"present", @"absent", @"late"]];
    [[self.window contentView] addSubview:self.attendanceStatusSelector];

    //Attendance Notes
    self.attNotesLabel = [[NSTextField alloc] initWithFrame:NSMakeRect(20, 150, 100, 24)];
    [self.attNotesLabel setStringValue:@"Notes:"];
    [self.attNotesLabel setBezeled:NO]; [self.attNotesLabel setDrawsBackground:NO]; [self.attNotesLabel setEditable:NO];
    [[self.window contentView] addSubview:self.attNotesLabel];
    self.attendanceNotesField = [[NSTextField alloc] initWithFrame:NSMakeRect(130, 150, 200, 24)];
    [[self.window contentView] addSubview:self.attendanceNotesField];

    // AttendanceButton
    self.addAttButton = [[NSButton alloc] initWithFrame:NSMakeRect(340, 150, 100, 24)];
    [self.addAttButton setTitle:@"Add Attendance"];
    [self.addAttButton setTarget:self];
    [self.addAttButton setAction:@selector(addAttendance:)];
    [[self.window contentView] addSubview:self.addAttButton];

    self.attLabel = [[NSTextField alloc] initWithFrame:NSMakeRect(20, 120, 200, 24)];
    [self.attLabel setStringValue:@"Selected Client Attendance:"];
    [self.attLabel setBezeled:NO]; [self.attLabel setDrawsBackground:NO]; [self.attLabel setEditable:NO];
    [[self.window contentView] addSubview:self.attLabel];

    
    self.attScroll = [[NSScrollView alloc] initWithFrame:NSMakeRect(20, 40, 560, 70)];
    self.attendanceView = [[NSTextView alloc] initWithFrame:NSMakeRect(0, 0, 560, 70)];
    [self.attendanceView setEditable:NO];
    [self.attScroll setDocumentView:self.attendanceView];
    [[self.window contentView] addSubview:self.attScroll];

    // Clients table view
    
    self.tableScroll = [[NSScrollView alloc] initWithFrame:NSMakeRect(20, 20, 560, 190)]; // Adjusted height if needed

    self.tableView = [[NSTableView alloc] initWithFrame:[[self.tableScroll contentView] bounds]];

    // Table columns
    NSTableColumn *idColumn = [[NSTableColumn alloc] initWithIdentifier:@"ID"];
    [idColumn setWidth:50];
    [[idColumn headerCell] setStringValue:@"ID"];
    [self.tableView addTableColumn:idColumn];

    NSTableColumn *nameColumn = [[NSTableColumn alloc] initWithIdentifier:@"Name"];
    [nameColumn setWidth:150];
    [[nameColumn headerCell] setStringValue:@"Name"];
    [self.tableView addTableColumn:nameColumn];

    NSTableColumn *addressColumn = [[NSTableColumn alloc] initWithIdentifier:@"Address"];
    [addressColumn setWidth:200];
    [[addressColumn headerCell] setStringValue:@"Address"];
    [self.tableView addTableColumn:addressColumn];

    NSTableColumn *balanceColumn = [[NSTableColumn alloc] initWithIdentifier:@"Balance"];
    [balanceColumn setWidth:100];
    [[balanceColumn headerCell] setStringValue:@"Balance"];
    [self.tableView addTableColumn:balanceColumn];

    [self.tableView setDataSource:self];
    [self.tableView setDelegate:self];
    [self.tableScroll setDocumentView:self.tableView];
    [[self.window contentView] addSubview:self.tableScroll];

    
    
    setViewState(ClientViewState::welcome);
    [self updateViewLayout];
    
    // Initial load of client database set-up
    [self updateClientSelector];
    
    NSString *docsDir = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)firstObject];
    NSString *dbPathString = [docsDir stringByAppendingPathComponent:@"clients.db"];
    std::string dbPath = [dbPathString UTF8String];
    if (!initDatabase(dbPath)){
        NSLog(@"error: Database init failed! Check console for details.");
        NSAlert *alert = [[NSAlert alloc]init];
        [alert setMessageText:@"db Error"];
        [alert runModal];
        return;
    }
    loadClients();
    
    /*setViewState(ClientViewState::ClientManagementMainView);
    
    [self updateViewLayout];*/
    
    [self updateClientSelector];
    [self.tableView reloadData];
    [self.window makeKeyAndOrderFront:nil];
}

- (void)applicationWillTerminate:(NSNotification *)aNotification{
    if (db != nullptr) {
        sqlite3_close(db);
        db = nullptr;
    }
}

- (void)enterAppMain:(id)sender {
    setViewState(ClientViewState::ClientManagementMainView);
    [self updateViewLayout];
    [self.tableView reloadData];
}

- (void)addClient:(id)sender {
    std::string name = [[self.nameField stringValue] UTF8String];
    std::string address = [[self.addressField stringValue] UTF8String];
    std::string programType = [[[self.programTypeSelector selectedItem] title] UTF8String];
    double initialBalance = [self.initialBalanceField doubleValue];

    addClient(name, address, programType, initialBalance);

    [self.nameField setStringValue:@""];
    [self.addressField setStringValue:@""];
    [self.initialBalanceField setStringValue:@""];
    [self updateClientSelector];
    [self.tableView reloadData];
}

- (void)addPayment:(id)sender {
    double amount = [self.paymentAmountField doubleValue];
    NSInteger selectedIndex = [self.clientSelector selectedTag];
    addPayment(static_cast<size_t>(selectedIndex), amount);

    [self.paymentAmountField setStringValue:@""];
    [self.tableView reloadData];

    // Update payments view if this client is selected
    NSInteger selectedRow = [self.tableView selectedRow];
    if (selectedRow == selectedIndex) {
        [self updatePaymentsViewForRow:selectedRow];
    }
}

- (void)addAttendance:(id)sender {
    NSInteger selectedRow = [self.tableView selectedRow];
    if (selectedRow < 0) return;  // Guard first

    const auto& clts = getClients();
    if (selectedRow >= static_cast<NSInteger>(clts.size())) return;  // Bounds check
    int clientId = clts[selectedRow].id;
    std::string date = [[self.attendanceDateField stringValue] UTF8String];
    std::string status = [[[self.attendanceStatusSelector selectedItem] title] UTF8String];  // Fixed: selectedItem
    std::string notes = [[self.attendanceNotesField stringValue] UTF8String];

    addAttendance(clientId, date, status, notes);

    // Clear fields
    [self.attendanceDateField setStringValue:@""];
    [self.attendanceStatusSelector selectItemAtIndex:0];
    [self.attendanceNotesField setStringValue:@""];

    // Refresh
    [self.tableView reloadData];
    [self updateAttendanceViewForRow:selectedRow];  // New method
}

- (void)updateClientDetailViewsForId:(int)clientId {
    const auto& clients = getClients();
    
    NSInteger rowIndex = -1;
    
    for (size_t i = 0; i < clients.size(); i++) {
        if (clients[i].id == clientId) {
            rowIndex = static_cast<NSInteger>(i);
            break;
        }
    }
    
    if (rowIndex >= 0) {
        [self updatePaymentsViewForRow:rowIndex];
        [self updateAttendanceViewForRow:rowIndex];
        
    } else {
        NSLog(@"Error: Client ID  %d not found in the cache", clientId);
        [self.paymentsView setString: @""];
        [self.attendanceView setString: @""];
    }
}

- (void)updateClientSelector {
    [self.clientSelector removeAllItems];
    const auto& clts = getClients();
    for (size_t i = 0; i < clts.size(); ++i) {
        [self.clientSelector addItemWithTitle:[NSString stringWithUTF8String:clts[i].name.c_str()]];
        [[self.clientSelector lastItem] setTag:static_cast<NSInteger>(i)];
    }
}

- (void)ViewClientDetails:(id)sender {
    NSInteger selectedIndex = [self.clientSelector selectedTag];
    
    if (selectedIndex < 0) {
        NSLog(@"Error This Client Was Not Found");
        return;
    }
    setViewState(ClientViewState::ClientDetails);
    
    [self updateViewLayout];
    [self updateClientDetailViewsForId:(int)selectedIndex];
}

- (void)updatePaymentsViewForRow:(NSInteger)row {
    if (row < 0 || static_cast<size_t>(row) >= getClients().size()) {
        [self.paymentsView setString:@""];
        return;
    }

    const auto& clts = getClients();
    const std::vector<Payment>& payments = clts[row].payments;
    std::stringstream ss;
    for (const auto& p : payments) {
        ss << "Date: " << p.date << ", Amount: " << p.amount << "\n";
    }

    [self.paymentsView setString:[NSString stringWithUTF8String:ss.str().c_str()]];
}

// Update attendance view
- (void)updateAttendanceViewForRow:(NSInteger)row {
    if (row < 0 || static_cast<size_t>(row) >= getClients().size()) {
        [self.attendanceView setString:@""];
        return;
    }

    const auto& clts = getClients();
    const std::vector<Attendance>& att = clts[row].attendance;
    std::stringstream ss;
    for (const auto& a : att) {
        ss << "Date: " << a.date << ", Status: " << a.status << ", Notes: " << a.notes << "\n";
    }

    [self.attendanceView setString:[NSString stringWithUTF8String:ss.str().c_str()]];
}

- (NSInteger)numberOfRowsInTableView:(NSTableView *)tableView {
    return getClients().size();
}

- (NSView *)tableView:(NSTableView *)tableView viewForTableColumn:(NSTableColumn *)tableColumn row:(NSInteger)row {
    if (row < 0 || static_cast<size_t>(row) >= getClients().size()) return nil;  // Guard

    NSString *identifier = [tableColumn identifier];
    NSTextField *cell = [tableView makeViewWithIdentifier:identifier owner:self];
    if (cell == nil) {
        cell = [[NSTextField alloc] init];
        [cell setIdentifier:identifier];
        [cell setBackgroundColor:[NSColor clearColor]];
        [cell setBordered:NO];
        [cell setEditable:NO];
    }

    const auto& clts = getClients();
    const Client &c = clts[row];
    if ([identifier isEqualToString:@"ID"]) {
        [cell setStringValue:[NSString stringWithFormat:@"%d", c.id]];
    } else if ([identifier isEqualToString:@"Name"]) {
        [cell setStringValue:[NSString stringWithUTF8String:c.name.c_str()]];
    } else if ([identifier isEqualToString:@"Address"]) {
        [cell setStringValue:[NSString stringWithUTF8String:c.address.c_str()]];
    } else if ([identifier isEqualToString:@"Balance"]) {
        [cell setStringValue:[NSString stringWithFormat:@"%.2f", c.balance]];
    }

    return cell;
}

- (void)tableViewSelectionDidChange:(NSNotification *)notification {
    NSInteger row = [self.tableView selectedRow];
    [self updatePaymentsViewForRow:row];
    [self updateAttendanceViewForRow:row];  // New: Update attendance too
    [self updateClientSelector];  // Refresh selector on selection change
}

@end
