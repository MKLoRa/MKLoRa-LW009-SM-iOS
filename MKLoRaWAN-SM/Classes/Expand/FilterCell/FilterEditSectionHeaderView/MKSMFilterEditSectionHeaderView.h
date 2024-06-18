//
//  MKSMFilterEditSectionHeaderView.h
//  MKLoRaWAN-SM_Example
//
//  Created by aa on 2024/6/7.
//  Copyright © 2024 aadyx2007@163.com. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface MKSMFilterEditSectionHeaderViewModel : NSObject

/// sectionHeader所在index
@property (nonatomic, assign)NSInteger index;

@property (nonatomic, copy)NSString *msg;

@property (nonatomic, strong)UIColor *contentColor;

@end

@protocol MKSMFilterEditSectionHeaderViewDelegate <NSObject>

/// 加号点击事件
/// @param index 所在index
- (void)mk_sm_filterEditSectionHeaderView_addButtonPressed:(NSInteger)index;

/// 减号点击事件
/// @param index 所在index
- (void)mk_sm_filterEditSectionHeaderView_subButtonPressed:(NSInteger)index;

@end

@interface MKSMFilterEditSectionHeaderView : UITableViewHeaderFooterView

@property (nonatomic, strong)MKSMFilterEditSectionHeaderViewModel *dataModel;

@property (nonatomic, weak)id <MKSMFilterEditSectionHeaderViewDelegate>delegate;

+ (MKSMFilterEditSectionHeaderView *)initHeaderViewWithTableView:(UITableView *)tableView;

@end

NS_ASSUME_NONNULL_END
