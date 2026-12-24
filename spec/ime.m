#import <AppKit/AppKit.h>

void garnet_test_compose(void *ptr) {
    @autoreleasepool {
        id<NSTextInputClient> client = (__bridge id<NSTextInputClient>)ptr;
        NSRange current = NSMakeRange(NSNotFound, 0);
        [client setMarkedText:@"みず" selectedRange:NSMakeRange(2, 0) replacementRange:current];
        [client insertText:@"水" replacementRange:current];
    }
}
