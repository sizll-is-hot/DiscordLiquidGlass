#import <UIKit/UIKit.h>

static BOOL HasGlassSubview(UIView *view) {
    return [view viewWithTag:998877] != nil;
}

static void ApplyLiquidGlassToView(UIView *view, BOOL makeCapsule) {
    if (!view || HasGlassSubview(view)) return;

    Class glassClass = NSClassFromString(@"UIGlassEffect");
    UIVisualEffect *effect = nil;

    if (glassClass) {
        effect = [[glassClass alloc] init];
        @try {
            [effect setValue:@YES forKey:@"interactive"];
        } @catch (NSException *e) {}
    } else {
        effect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark];
    }

    UIVisualEffectView *glassView = [[UIVisualEffectView alloc] initWithEffect:effect];
    glassView.frame = view.bounds;
    glassView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    glassView.userInteractionEnabled = NO;

    CGFloat radius = makeCapsule ? (view.bounds.size.height / 2.0) : view.layer.cornerRadius;
    if (radius < 12.0 && view.bounds.size.height <= 64.0) {
        radius = view.bounds.size.height / 2.0;
    }

    glassView.layer.cornerRadius = radius;
    if (@available(iOS 13.0, *)) {
        glassView.layer.cornerCurve = kCACornerCurveContinuous;
    }
    glassView.clipsToBounds = YES;
    glassView.tag = 998877;

    view.backgroundColor = [UIColor clearColor];
    view.layer.borderWidth = 0.0;
    [view insertSubview:glassView atIndex:0];
}

static BOOL IsFullScreenContainer(UIView *view) {
    CGFloat screenW = [UIScreen mainScreen].bounds.size.width;
    CGFloat screenH = [UIScreen mainScreen].bounds.size.height;
    return (view.bounds.size.width >= screenW * 0.92 && view.bounds.size.height >= screenH * 0.75);
}

static BOOL ShouldApplyGlass(UIView *view, BOOL *outCapsule) {
    if (IsFullScreenContainer(view)) return NO;

    CGFloat screenW = [UIScreen mainScreen].bounds.size.width;
    CGFloat screenH = [UIScreen mainScreen].bounds.size.height;
    CGFloat w = view.bounds.size.width;
    CGFloat h = view.bounds.size.height;

    if (w < 28.0 || h < 24.0) return NO;

    NSString *label = view.accessibilityLabel.lowercaseString ?: @"";
    NSString *ident = view.accessibilityIdentifier.lowercaseString ?: @"";
    CGRect frameInWindow = [view convertRect:view.bounds toView:nil];

    // 1. Chat input bar & action pills (iOS Messages style capsule)
    if ([ident containsString:@"chat-input"] ||
        [ident containsString:@"message-input"] ||
        [label containsString:@"message "] ||
        [label containsString:@"send message"] ||
        [label containsString:@"open gift"] ||
        [label containsString:@"open emoji"]) {
        *outCapsule = YES;
        return YES;
    }

    // 2. Bottom "You" navigation bar & floating bottom bars
    if ((frameInWindow.origin.y >= screenH - 115.0) &&
        w >= screenW * 0.45 &&
        h >= 40.0 && h <= 95.0 &&
        view.backgroundColor != nil &&
        ![view.backgroundColor isEqual:[UIColor clearColor]]) {
        *outCapsule = (w < screenW * 0.96);
        return YES;
    }

    // 3. Top header bar & search bar
    if ((frameInWindow.origin.y <= 115.0) &&
        w >= screenW * 0.35 &&
        h >= 32.0 && h <= 64.0 &&
        view.backgroundColor != nil &&
        ![view.backgroundColor isEqual:[UIColor clearColor]]) {
        *outCapsule = YES;
        return YES;
    }

    // 4. Rounded cards, embeds, action buttons, and floating pills
    if (view.layer.cornerRadius >= 12.0 &&
        h >= 28.0 && h <= 260.0 &&
        view.backgroundColor != nil &&
        ![view.backgroundColor isEqual:[UIColor clearColor]]) {
        *outCapsule = (h <= 56.0 && view.layer.cornerRadius >= 16.0);
        return YES;
    }

    return NO;
}

%hook UIView

- (void)layoutSubviews {
    %orig;

    UIVisualEffectView *existing = (UIVisualEffectView *)[self viewWithTag:998877];
    if (existing) {
        existing.frame = self.bounds;
        if (existing.layer.cornerRadius > 0 && self.bounds.size.height <= 64.0) {
            existing.layer.cornerRadius = self.bounds.size.height / 2.0;
        }
        return;
    }

    NSString *cls = NSStringFromClass([self class]);
    if ([cls isEqualToString:@"RCTView"] ||
        [cls isEqualToString:@"RCTSurfaceHostingView"] ||
        [self isKindOfClass:[UITabBar class]] ||
        [self isKindOfClass:[UINavigationBar class]]) {
        BOOL capsule = NO;
        if (ShouldApplyGlass(self, &capsule)) {
            ApplyLiquidGlassToView(self, capsule);
        }
    }
}

%end
