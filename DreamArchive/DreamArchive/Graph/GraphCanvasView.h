#import <UIKit/UIKit.h>

@class UniverseGraph;
@class GraphNode;

NS_ASSUME_NONNULL_BEGIN

@class GraphCanvasView;

@protocol GraphCanvasDelegate <NSObject>
- (void)graphCanvas:(GraphCanvasView *)canvas didTapNode:(GraphNode *)node;
@end

@interface GraphCanvasView : UIView

@property (nonatomic, strong, nullable) UniverseGraph *graph;
@property (nonatomic, weak, nullable)   id<GraphCanvasDelegate> delegate;
@property (nonatomic, strong, nullable) NSString *highlightedNodeID;

- (void)reload;

@end

NS_ASSUME_NONNULL_END
