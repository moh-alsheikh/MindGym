// MindGym Plus: macOS AppKit + WebKit desktop host.
// This compiles into a real Mach-O application on the user's Mac.
// All game UI/code lives in the bundled local HTML file.
#import <Cocoa/Cocoa.h>
#import <WebKit/WebKit.h>

static const NSUInteger MaxBackupSize = 5 * 1024 * 1024;

static void ShowError(NSString *title, NSString *detail) {
    NSAlert *alert = [[NSAlert alloc] init];
    alert.alertStyle = NSAlertStyleWarning;
    alert.messageText = title;
    alert.informativeText = detail ?: @"An unexpected error occurred.";
    [alert addButtonWithTitle:@"OK"];
    [alert runModal];
}

static NSString *JSONLiteral(NSString *value) {
    // Wrap in an array so this also works with older Foundation JSON versions.
    NSData *data = [NSJSONSerialization dataWithJSONObject:@[value ?: @""]
        options:0 error:NULL];
    NSString *json = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    if (!json) return @"\"\"";
    // U+2028/U+2029 are JavaScript line separators on older WebKit engines.
    json = [json stringByReplacingOccurrencesOfString:[NSString stringWithFormat:@"%C", (unichar)0x2028] withString:@"\\u2028"];
    json = [json stringByReplacingOccurrencesOfString:[NSString stringWithFormat:@"%C", (unichar)0x2029] withString:@"\\u2029"];
    return [NSString stringWithFormat:@"(%@)[0]", json];
}

static BOOL ValidBackup(NSData *data) {
    if (!data || data.length == 0 || data.length > MaxBackupSize) return NO;
    id object = [NSJSONSerialization JSONObjectWithData:data options:0 error:NULL];
    return [object isKindOfClass:[NSDictionary class]] &&
        [((NSDictionary *)object)[@"hist"] isKindOfClass:[NSArray class]];
}

@interface MindGymDelegate : NSObject <NSApplicationDelegate, WKScriptMessageHandler, WKNavigationDelegate>
@property(nonatomic,strong) NSWindow *window;
@property(nonatomic,strong) WKWebView *webView;
@property(nonatomic,strong) NSURL *progressURL;
@property(nonatomic,strong) NSURL *htmlURL;
@end

@implementation MindGymDelegate

- (void)setupMenus {
    NSMenu *mainMenu = [[NSMenu alloc] init];
    NSMenuItem *app = [[NSMenuItem alloc] init];
    [mainMenu addItem:app];
    NSMenu *appMenu = [[NSMenu alloc] initWithTitle:@"MindGym Plus"];
    app.submenu = appMenu;
    [appMenu addItemWithTitle:@"About MindGym Plus" action:@selector(orderFrontStandardAboutPanel:) keyEquivalent:@""];
    [appMenu addItem:[NSMenuItem separatorItem]];
    [appMenu addItemWithTitle:@"Hide MindGym Plus" action:@selector(hide:) keyEquivalent:@"h"];
    [appMenu addItem:[NSMenuItem separatorItem]];
    [appMenu addItemWithTitle:@"Quit MindGym Plus" action:@selector(terminate:) keyEquivalent:@"q"];

    NSMenuItem *edit = [[NSMenuItem alloc] initWithTitle:@"Edit" action:NULL keyEquivalent:@""];
    [mainMenu addItem:edit];
    NSMenu *editMenu = [[NSMenu alloc] initWithTitle:@"Edit"];
    edit.submenu = editMenu;
    [editMenu addItemWithTitle:@"Undo" action:@selector(undo:) keyEquivalent:@"z"];
    [editMenu addItem:[NSMenuItem separatorItem]];
    [editMenu addItemWithTitle:@"Cut" action:@selector(cut:) keyEquivalent:@"x"];
    [editMenu addItemWithTitle:@"Copy" action:@selector(copy:) keyEquivalent:@"c"];
    [editMenu addItemWithTitle:@"Paste" action:@selector(paste:) keyEquivalent:@"v"];
    [editMenu addItemWithTitle:@"Select All" action:@selector(selectAll:) keyEquivalent:@"a"];

    NSMenuItem *windowItem = [[NSMenuItem alloc] initWithTitle:@"Window" action:NULL keyEquivalent:@""];
    [mainMenu addItem:windowItem];
    NSMenu *windowMenu = [[NSMenu alloc] initWithTitle:@"Window"];
    windowItem.submenu = windowMenu;
    [windowMenu addItemWithTitle:@"Minimize" action:@selector(performMiniaturize:) keyEquivalent:@"m"];
    [windowMenu addItemWithTitle:@"Zoom" action:@selector(performZoom:) keyEquivalent:@""];
    [windowMenu addItemWithTitle:@"Close" action:@selector(performClose:) keyEquivalent:@"w"];
    NSApp.windowsMenu = windowMenu;
    NSApp.mainMenu = mainMenu;
}

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    [self setupMenus];
    self.htmlURL = [[NSBundle mainBundle] URLForResource:@"MindGym" withExtension:@"html"];
    if (!self.htmlURL) {
        ShowError(@"MindGym cannot start", @"The bundled game file is missing. Reinstall MindGym.");
        [NSApp terminate:nil];
        return;
    }

    NSFileManager *fm = [NSFileManager defaultManager];
    NSURL *base = [[fm URLsForDirectory:NSApplicationSupportDirectory inDomains:NSUserDomainMask] firstObject];
    NSURL *dir = [base URLByAppendingPathComponent:@"MindGym Plus" isDirectory:YES];
    NSError *error = nil;
    if (![fm createDirectoryAtURL:dir withIntermediateDirectories:YES attributes:nil error:&error]) {
        ShowError(@"Could not create the progress folder", error.localizedDescription);
        [NSApp terminate:nil];
        return;
    }
    self.progressURL = [dir URLByAppendingPathComponent:@"progress.json"];
    NSString *previous = @"";
    if ([fm fileExistsAtPath:self.progressURL.path]) {
        NSData *saved = [NSData dataWithContentsOfURL:self.progressURL];
        if (ValidBackup(saved)) {
            previous = [[NSString alloc] initWithData:saved encoding:NSUTF8StringEncoding] ?: @"";
        } else {
            // Preserve invalid/corrupt progress instead of silently deleting it.
            NSURL *backup = [dir URLByAppendingPathComponent:
                [NSString stringWithFormat:@"progress-unreadable-%@.json", [[NSUUID UUID] UUIDString]]];
            if (![fm moveItemAtURL:self.progressURL toURL:backup error:&error]) {
                ShowError(@"Could not preserve the previous progress file", error.localizedDescription);
                [NSApp terminate:nil];
                return;
            }
            ShowError(@"Previous progress could not be read", @"The previous file was preserved in the MindGym Plus application data folder. A new profile will be started.");
        }
    }

    WKWebViewConfiguration *configuration = [[WKWebViewConfiguration alloc] init];
    configuration.preferences.javaScriptCanOpenWindowsAutomatically = NO;
    WKUserContentController *controller = [[WKUserContentController alloc] init];
    NSString *source = [NSString stringWithFormat:@"window.__mgDesktopState=%@;", JSONLiteral(previous)];
    WKUserScript *script = [[WKUserScript alloc] initWithSource:source
        injectionTime:WKUserScriptInjectionTimeAtDocumentStart forMainFrameOnly:YES];
    [controller addUserScript:script];
    for (NSString *name in @[@"progress", @"backup", @"restore"]) {
        [controller addScriptMessageHandler:self name:name];
    }
    configuration.userContentController = controller;
    configuration.websiteDataStore = [WKWebsiteDataStore defaultDataStore];

    NSRect screen = [NSScreen mainScreen].visibleFrame;
    CGFloat width = MAX(500.0, MIN(1080.0, screen.size.width - 70.0));
    CGFloat height = MAX(440.0, MIN(820.0, screen.size.height - 70.0));
    NSRect frame = NSMakeRect(0, 0, width, height);
    self.window = [[NSWindow alloc] initWithContentRect:frame
        styleMask:(NSWindowStyleMaskTitled | NSWindowStyleMaskClosable |
                   NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable)
        backing:NSBackingStoreBuffered defer:NO];
    self.window.title = @"MindGym Plus";
    self.window.minSize = NSMakeSize(480, 420);
    self.window.releasedWhenClosed = NO;
    [self.window setFrameAutosaveName:@"MindGymPlusWindow"];
    self.webView = [[WKWebView alloc] initWithFrame:frame configuration:configuration];
    self.webView.navigationDelegate = self;
    self.webView.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
    self.window.contentView = self.webView;
    [self.webView loadFileURL:self.htmlURL allowingReadAccessToURL:
        [self.htmlURL URLByDeletingLastPathComponent]];
    if (![self.window setFrameUsingName:@"MindGymPlusWindow"]) [self.window center];
    [self.window makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];
}

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender {
    return YES;
}

- (BOOL)applicationShouldHandleReopen:(NSApplication *)sender hasVisibleWindows:(BOOL)visible {
    if (!visible) [self.window makeKeyAndOrderFront:nil];
    return YES;
}

- (void)applicationWillTerminate:(NSNotification *)notification {
    WKUserContentController *controller = self.webView.configuration.userContentController;
    for (NSString *name in @[@"progress",@"backup",@"restore"]) {
        [controller removeScriptMessageHandlerForName:name];
    }
}

- (void)webView:(WKWebView *)webView decidePolicyForNavigationAction:(WKNavigationAction *)action
        decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler {
    NSURL *url = action.request.URL;
    // Allow the bundled page only. This desktop app never launches a browser.
    BOOL local = url.isFileURL &&
        [url.URLByStandardizingPath.path isEqualToString:self.htmlURL.URLByStandardizingPath.path];
    BOOL blank = [url.absoluteString isEqualToString:@"about:blank"];
    decisionHandler((local || blank) ? WKNavigationActionPolicyAllow : WKNavigationActionPolicyCancel);
}

- (void)webView:(WKWebView *)webView didFailProvisionalNavigation:(WKNavigation *)navigation
        withError:(NSError *)error {
    if (error.code != NSURLErrorCancelled) ShowError(@"MindGym could not load", error.localizedDescription);
}

- (void)webView:(WKWebView *)webView didFailNavigation:(WKNavigation *)navigation
        withError:(NSError *)error {
    if (error.code != NSURLErrorCancelled) ShowError(@"MindGym could not load", error.localizedDescription);
}

- (void)userContentController:(WKUserContentController *)controller
        didReceiveScriptMessage:(WKScriptMessage *)message {
    if (!message.frameInfo.isMainFrame) return;
    if ([message.name isEqualToString:@"restore"]) {
        NSOpenPanel *panel = [NSOpenPanel openPanel];
        panel.allowedFileTypes = @[@"json"];
        panel.canChooseDirectories = NO;
        panel.canChooseFiles = YES;
        panel.allowsMultipleSelection = NO;
        [panel beginSheetModalForWindow:self.window completionHandler:^(NSModalResponse response) {
            if (response != NSModalResponseOK) return;
            NSData *data = [NSData dataWithContentsOfURL:panel.URL];
            if (!ValidBackup(data)) {
                ShowError(@"Invalid MindGym backup", @"Choose a MindGym JSON backup no larger than 5 MB.");
                return;
            }
            NSString *payload = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
            if (!payload) {
                ShowError(@"Invalid backup encoding", @"The backup is not valid UTF-8 text.");
                return;
            }
            NSString *javascript = [NSString stringWithFormat:@"window.__mgRestore(%@);", JSONLiteral(payload)];
            [self.webView evaluateJavaScript:javascript completionHandler:^(id result, NSError *error) {
                if (error) ShowError(@"Could not restore the backup", error.localizedDescription);
            }];
        }];
        return;
    }

    if (![message.body isKindOfClass:[NSString class]]) return;
    NSData *data = [(NSString *)message.body dataUsingEncoding:NSUTF8StringEncoding];
    if (!ValidBackup(data)) {
        ShowError(@"Could not save progress", @"MindGym received an invalid or oversized progress record.");
        return;
    }
    if ([message.name isEqualToString:@"progress"]) {
        NSError *error = nil;
        if (![data writeToURL:self.progressURL options:NSDataWritingAtomic error:&error]) {
            ShowError(@"Could not save progress", error.localizedDescription);
        }
    } else if ([message.name isEqualToString:@"backup"]) {
        NSSavePanel *panel = [NSSavePanel savePanel];
        panel.nameFieldStringValue = @"MindGym-backup.json";
        panel.allowedFileTypes = @[@"json"];
        [panel beginSheetModalForWindow:self.window completionHandler:^(NSModalResponse response) {
            if (response != NSModalResponseOK) return;
            NSError *error = nil;
            if (![data writeToURL:panel.URL options:NSDataWritingAtomic error:&error]) {
                ShowError(@"Could not export the backup", error.localizedDescription);
            }
        }];
    }
}
@end

int main(int argc, const char * argv[]) {
    @autoreleasepool {
        NSApplication *application = [NSApplication sharedApplication];
        [application setActivationPolicy:NSApplicationActivationPolicyRegular];
        __attribute__((objc_precise_lifetime)) MindGymDelegate *delegate = [[MindGymDelegate alloc] init];
        application.delegate = delegate;
        [application run];
        // Retain the delegate for the entire app lifecycle.
        (void)delegate;
    }
    return 0;
}
