#ifndef C_STB_H
#define C_STB_H

/*
 * 画像処理用 stb（stb_image / stb_image_resize2 / stb_image_write）の同梱先ターゲット。
 * 実体の導入とラッパー実装は #6 で行う。
 * ここではターゲット構成と C interop のリンクが成立することだけを保証する。
 */

int cstb_placeholder(void);

#endif /* C_STB_H */
