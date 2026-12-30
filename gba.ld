OUTPUT_ARCH(arm)
ENTRY(_start)
MEMORY { rom : ORIGIN = 0x08000000, LENGTH = 8M
         iw  : ORIGIN = 0x03000000, LENGTH = 0x7B00 }
SECTIONS {
 .text : { *(.start) *(.text*) *(.rodata*) . = ALIGN(4); } > rom
 .iwram : { __iw = .; *main.o(.iwram*) *sound.o(.iwram*) *tri.o(.iwram*) . = ALIGN(4); __iw_end = .; } > iw AT > rom
 __iw_load = LOADADDR(.iwram);
 /* fast code of the scenes: all at the same address, main.s copies in the one that is about to play */
 __ov = ALIGN(4);
 OVERLAY __ov : {
  .ov_balls { *balls.o(.iwram*) }
  .ov_land { *land.o(.iwram*) }
  .ov_water { *water.o(.iwram*) }
  .ov_knot { *knot.o(.iwram*) }
  .ov_cloth { *cloth.o(.iwram*) }
  .ov_dots { *dots.o(.iwram*) }
  .ov_fire { *fire.o(.iwram*) }
  .ov_sea { *sea.o(.iwram*) }
  .ov_wall { *wall.o(.iwram*) }
  .ov_wine { *wine.o(.iwram*) }
  .ov_marble { *marble.o(.iwram*) }
  .ov_stone { *stone.o(.iwram*) }
  .ov_face { *face.o(.iwram*) }
  .ov_hair { *hair.o(.iwram*) }
  .ov_man { *man.o(.iwram*) }
 } > iw AT > rom
 __size_balls = SIZEOF(.ov_balls);
 __size_land = SIZEOF(.ov_land);
 __size_water = SIZEOF(.ov_water);
 __size_knot = SIZEOF(.ov_knot);
 __size_cloth = SIZEOF(.ov_cloth);
 __size_dots = SIZEOF(.ov_dots);
 __size_fire = SIZEOF(.ov_fire);
 __size_sea = SIZEOF(.ov_sea);
 __size_wall = SIZEOF(.ov_wall);
 __size_wine = SIZEOF(.ov_wine);
 __size_marble = SIZEOF(.ov_marble);
 __size_stone = SIZEOF(.ov_stone);
 __size_face = SIZEOF(.ov_face);
 __size_hair = SIZEOF(.ov_hair);
 __size_man = SIZEOF(.ov_man);
 __ov_max = MAX(MAX(MAX(MAX(MAX(MAX(MAX(MAX(MAX(MAX(MAX(MAX(MAX(MAX(__size_balls,__size_land),__size_water),__size_knot),__size_cloth),__size_dots),__size_fire),__size_sea),__size_wall),__size_wine),__size_marble),__size_stone),__size_face),__size_hair),__size_man);
 .bss ALIGN(__ov + __ov_max,256) (NOLOAD) : { . = ALIGN(256); __bss = .; *(.bss.first) *(.bss*) . = ALIGN(4); __bss_end = .; } > iw
 /DISCARD/ : { *(.ARM.attributes) *(.comment) }
}
