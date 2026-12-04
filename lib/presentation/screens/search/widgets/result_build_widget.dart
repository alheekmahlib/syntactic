import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:material_ui/material_ui.dart';

import '/core/utils/constants/extensions/extensions.dart';
import '/core/utils/constants/extensions/highlight_extension.dart';
import '/presentation/screens/all_books/controller/extensions/books_getters.dart';
import '/presentation/screens/all_books/controller/extensions/books_ui.dart';
import '../../../../core/utils/constants/lottie.dart';
import '../../../../core/utils/helpers/app_text_styles.dart';
import '../../../../core/widgets/beige_container.dart';
import '../../all_books/controller/books_controller.dart';
import '../../all_books/data/models/page_model.dart';
import '../controller/search_controller.dart';

class ResultBuild extends StatelessWidget {
  final String bookType;
  ResultBuild({super.key, required this.bookType});

  final booksCtrl = AllBooksController.instance;
  // final searchCtrl = SearchControllers.instance;

  @override
  Widget build(BuildContext context) {
    // searchCtrl.state.bookType = bookType;
    return 'explanation' == bookType && !booksCtrl.downloadedBooks.value
        ? Column(
            children: [
              const Gap(64),
              Text(
                'noBooksDownloaded'.tr,
                textAlign: TextAlign.center,
                style: AppTextStyles.titleMedium(
                    color: Theme.of(context).colorScheme.surface,
                    fontWeight: FontWeight.w700,
                    fontSize: 18),
              ),
              const Gap(64),
            ],
          )
        : GetBuilder<SearchControllers>(builder: (searchCtrl) {
            return searchCtrl.state.searchResults.isEmpty
                ? searchLoading(height: 100.0)
                : PagingListener(
                    controller: searchCtrl.state.pagingController,
                    builder: (context, pagingState, fetchNextPage) =>
                        PagedListView<int, PageContent>(
                      state: pagingState,
                      fetchNextPage: fetchNextPage,
                      builderDelegate: PagedChildBuilderDelegate<PageContent>(
                        itemBuilder: (context, result, index) {
                          return GestureDetector(
                            onTap: () => booksCtrl.moveToBookPage(
                              result.pageNumber - 1,
                              result.bookNumber,
                              type: booksCtrl.state
                                  .booksList[result.bookNumber - 1].bookType,
                            ),
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 24.0, vertical: 6.0),
                              child: BeigeContainer(
                                width: 380,
                                color: Theme.of(context)
                                    .colorScheme
                                    .surface
                                    .withValues(alpha: .15),
                                myWidget: Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16.0, vertical: 8.0),
                                      child: RichText(
                                        text: TextSpan(
                                          children: result.content
                                              .toFlutterTextWithSearchHighlight(
                                                  searchCtrl.state
                                                      .searchController.text),
                                          style: AppTextStyles.titleMedium(
                                              fontSize: 18.0,
                                              fontWeight: FontWeight.w500,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                              height: 1.5),
                                        ),
                                        textAlign: TextAlign.justify,
                                        textDirection: TextDirection.rtl,
                                      ),
                                    ),
                                    Container(
                                      height: 32,
                                      width: Get.width,
                                      alignment: Alignment.center,
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 8.0),
                                      decoration: BoxDecoration(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .surface,
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(4))),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            flex: 3,
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                result.bookTitle,
                                                style:
                                                    AppTextStyles.titleMedium(
                                                  fontSize: 14.0,
                                                  fontWeight: FontWeight.bold,
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .secondary,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ),
                                          const Gap(16),
                                          context.vDivider(
                                              height: 20,
                                              color: context.theme.canvasColor),
                                          const Gap(16),
                                          Expanded(
                                            flex: 6,
                                            child: Text(
                                              booksCtrl
                                                  .getChaptersByPage(
                                                      result.bookNumber,
                                                      result.pageNumber)
                                                  .chapterName,
                                              style: AppTextStyles.titleMedium(
                                                fontSize: 16.0,
                                                fontWeight: FontWeight.w500,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .secondary,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
          });
  }
}
